import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:image/image.dart' as img;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'agent.dart';
import 'domain.dart';
import 'evidence.dart';

String randomToken([int n = 32]) {
  final random = Random.secure();
  return base64UrlEncode(
    List<int>.generate(n, (_) => random.nextInt(256)),
  ).replaceAll('=', '');
}

String digest(String s) => sha256.convert(utf8.encode(s)).toString();
bool constantEquals(String a, String b) {
  final x = utf8.encode(a), y = utf8.encode(b);
  var v = x.length ^ y.length;
  final n = max(x.length, y.length);
  for (var i = 0; i < n; i++) {
    v |= (i < x.length ? x[i] : 0) ^ (i < y.length ? y[i] : 0);
  }
  return v == 0;
}

Result jsonResult(Object value, [int status = 200]) => Response(
  status,
  body: Body.fromString(jsonEncode(value), mimeType: MimeType.json),
  headers: Headers.build((h) {
    h['Cache-Control'] = ['no-store'];
    h['X-Content-Type-Options'] = ['nosniff'];
    h['Referrer-Policy'] = ['strict-origin-when-cross-origin'];
  }),
);

Future<Map<String, dynamic>> readJson(
  Request request, {
  int maxLength = 12000,
}) async {
  try {
    // Relic enforces a byte limit while streaming (including chunked bodies),
    // before decoding/collecting arbitrary attacker-controlled content.
    final content = await request.readAsString(
      encoding: utf8,
      maxLength: maxLength,
    );
    final value = jsonDecode(content);
    if (value is! Map<String, dynamic>) throw const FormatException();
    return value;
  } on MaxBodySizeExceeded {
    throw RequestTooLarge();
  } on FormatException {
    throw InputError('Send a JSON object encoded as UTF-8.');
  }
}

class RequestTooLarge implements Exception {}

String header(Request r, String name) => r.headers[name]?.first ?? '';

/// Single-process, bounded fixed-window limiter; production needs a shared limiter.
class WriteLimiter {
  final Map<String, List<DateTime>> _hits = {};
  bool allow(String key, {DateTime? now, int maxHits = 30}) {
    final current = now ?? DateTime.now().toUtc();
    _hits.removeWhere(
      (_, v) => v.isEmpty || current.difference(v.last).inMinutes >= 2,
    );
    if (_hits.length > 5000 && !_hits.containsKey(key)) return false;
    final list = _hits.putIfAbsent(key, () => []);
    list.removeWhere(
      (t) => current.difference(t) >= const Duration(minutes: 1),
    );
    if (list.length >= maxHits) return false;
    list.add(current);
    return true;
  }
}

final _limiter = WriteLimiter();
bool limit(Request request) {
  if (Serverpod.instance.runMode != ServerpodRunMode.production &&
      Platform.environment['NISHAAN_TESTING'] == '1') {
    return true;
  }
  // Never trust client-supplied Forwarded/X-Forwarded-For for this bound.
  // Behind a proxy clients share the proxy's bucket: use an edge limiter in production.
  return _limiter.allow(request.connectionInfo.remote.address.toString());
}

Future<DiscoveryTask?> owned(
  Session session,
  String taskKey,
  Request request,
) async {
  if (!RegExp(r'^[A-Za-z0-9_-]{12,60}$').hasMatch(taskKey)) return null;
  final token = header(request, 'X-Task-Token');
  if (token.length < 30 || token.length > 100) return null;
  final task = await DiscoveryTask.db.findFirstRow(
    session,
    where: (t) => t.taskKey.equals(taskKey),
  );
  if (task == null || !constantEquals(task.accessHash, digest(token))) {
    return null;
  }
  return task;
}

Map<String, dynamic> publicStory(StoryRecord s) => {
  'storyKey': s.storyKey,
  'title': s.title,
  'latitude': s.latitude,
  'longitude': s.longitude,
  'text': s.text,
  'sourceUrl': s.sourceUrl,
  'sourceLabel': s.sourceLabel,
  'sourceKind': s.sourceKind,
  'reviewStatus': s.reviewStatus,
  'hasImage': s.mediaPath != null,
  'mediaAlt': s.mediaAlt,
  'hasAudio': s.audioPath != null,
  'audioTranscript': s.audioTranscript,
  'createdAt': s.createdAt.toIso8601String(),
};

const _contextMatched = 'Live source matched to place · memory unverified';
const _contextPending = 'Contributor source · memory unverified';
const _sourceReviewed = 'Curator checked source · memory unverified';

Future<Map<String, dynamic>> taskView(
  Session session,
  DiscoveryTask task,
) async {
  final model = Map<String, dynamic>.from(jsonDecode(task.modelJson) as Map)
    ..removeWhere(
      (key, _) => const {
        'nearby',
        'records',
        'references',
        'register',
        'snapshot',
        'accounts',
        'checked',
        'lease',
        'pendingModel',
        'modelDisabled',
        'resuming',
      }.contains(key),
    );
  final pending = await StoryRecord.db.find(
    session,
    where: (t) =>
        t.taskKey.equals(task.taskKey) & t.sourceKind.equals('community'),
    orderByList: (t) => [t.createdAt.desc()],
    limit: 20,
  );
  return {
    'taskKey': task.taskKey,
    'area': task.area,
    'latitude': task.latitude,
    'longitude': task.longitude,
    'radiusMeters': task.radiusMeters,
    'goal': task.goal,
    'mode': task.mode,
    'status': task.status,
    'plan': jsonDecode(task.planJson),
    'events': jsonDecode(task.eventsJson),
    'results': jsonDecode(task.resultsJson),
    'model': model,
    'contributions': pending.map(publicStory).toList(),
    'createdAt': task.createdAt.toIso8601String(),
    'updatedAt': task.updatedAt.toIso8601String(),
  };
}

class InfoRoute extends Route {
  final String kind;
  InfoRoute(this.kind);
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (kind == 'health') {
      String? release;
      final stamp = File('assets/data/release-commit.txt');
      if (await stamp.exists()) release = (await stamp.readAsString()).trim();
      try {
        await DiscoveryTask.db
            .findFirstRow(session)
            .timeout(const Duration(seconds: 3));
      } catch (_) {
        return jsonResult({'ok': false, 'databaseReady': false}, 503);
      }
      return jsonResult({
        'ok': true,
        'databaseReady': true,
        'backend': 'Serverpod 4.2 + PostgreSQL',
        'runMode': Serverpod.instance.runMode,
        if (release != null && RegExp(r'^[0-9a-f]{40}$').hasMatch(release))
          'releaseCommit': release,
      });
    }
    if (kind == 'catalog') {
      final raw =
          jsonDecode(
                await File('assets/data/wikidata_snapshot.json').readAsString(),
              )
              as List;
      return jsonResult({
        'places': raw,
        'label': 'Wikidata snapshot · 20 Dec 2026 IST (19 Dec UTC)',
        'license': 'CC0',
      });
    }
    final stories = await StoryRecord.db.find(
      session,
      where: (t) => t.reviewStatus.equals('approved'),
      orderByList: (t) => [t.createdAt.desc()],
      limit: 80,
    );
    final taskKeys = stories
        .where((s) => s.sourceKind != 'community')
        .map((s) => s.taskKey)
        .toSet();
    final tasks = taskKeys.isEmpty
        ? <DiscoveryTask>[]
        : await DiscoveryTask.db.find(
            session,
            where: (t) => t.taskKey.inSet(taskKeys),
          );
    final evidence = <String, Map>{};
    for (final task in tasks) {
      for (final result
          in (jsonDecode(task.resultsJson) as List).whereType<Map>()) {
        evidence['${task.taskKey}_${result['qid']}'] = result;
      }
    }
    return jsonResult({
      'stories': [
        for (final story in stories)
          {
            ...publicStory(story),
            if (evidence[story.storyKey] case final card?) ...{
              'claims': card['claims'],
              'evidenceLabel': card['evidenceLabel'],
              'conflictingYears': card['conflictingYears'],
              'sourceMode': card['sourceMode'],
              'coordinateCheck': card['coordinateCheck'],
              'institutionalMatch': card['institutionalMatch'],
            },
          },
      ],
    });
  }
}

class TaskCreateRoute extends Route {
  TaskCreateRoute() : super(methods: {Method.post});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (!limit(request)) {
      return jsonResult({
        'error': 'Too many requests. Please wait a minute.',
      }, 429);
    }
    var reserved = false;
    try {
      final values = normalizeTask(await readJson(request));
      if (!reserveAgent()) {
        return jsonResult({
          'error': 'The research desk is busy. Please try again shortly.',
        }, 503);
      }
      reserved = true;
      final token = randomToken();
      final now = DateTime.now().toUtc();
      var task = DiscoveryTask(
        taskKey: randomToken(15),
        accessHash: digest(token),
        area: values['area'],
        latitude: values['latitude'],
        longitude: values['longitude'],
        radiusMeters: values['radius'],
        goal: values['goal'],
        mode: values['mode'],
        status: 'queued',
        planJson: '[]',
        eventsJson: '[]',
        resultsJson: '[]',
        modelJson: jsonEncode({'useAi': values['useAi']}),
        simulateFailure: values['simulateFailure'],
        createdAt: now,
        updatedAt: now,
      );
      task = await DiscoveryTask.db.insertRow(session, task);
      launchDiscovery(task.id!);
      reserved = false; // Ownership of the slot passed to the worker.
      return jsonResult({
        'taskKey': task.taskKey,
        'token': token,
        'status': task.status,
      }, 201);
    } on RequestTooLarge {
      return jsonResult({'error': 'Request body is too large.'}, 413);
    } on InputError catch (e) {
      return jsonResult({'error': e.message}, 400);
    } catch (e) {
      session.log(
        'Task create failed: ${e.runtimeType}',
        level: LogLevel.warning,
      );
      return jsonResult({'error': 'Could not start this task.'}, 500);
    } finally {
      if (reserved) releaseAgent();
    }
  }
}

class TaskDetailRoute extends Route {
  @override
  Future<Result> handleCall(Session session, Request request) async {
    final key = request.pathParameters.raw[#taskKey] ?? '';
    final task = await owned(session, key, request);
    if (task == null) {
      return jsonResult({'error': 'Task not found or access denied.'}, 404);
    }
    return jsonResult(await taskView(session, task));
  }
}

class TaskApproveRoute extends Route {
  TaskApproveRoute() : super(methods: {Method.post});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (!limit(request)) {
      return jsonResult({
        'error': 'Too many requests. Please wait a minute.',
      }, 429);
    }
    final key = request.pathParameters.raw[#taskKey] ?? '';
    final owner = await owned(session, key, request);
    if (owner == null) {
      return jsonResult({'error': 'Task not found or access denied.'}, 404);
    }
    try {
      final body = await readJson(request);
      if (body['confirm'] != true) {
        return jsonResult({'error': 'Explicit approval is required.'}, 400);
      }
      var outcome = '';
      await session.db.transaction((tx) async {
        final task = await DiscoveryTask.db.findById(
          session,
          owner.id!,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (task == null) {
          outcome = 'missing';
          return;
        }
        if (task.status == 'completed') {
          outcome = 'already';
          return;
        }
        if (task.status != 'awaiting_approval') {
          outcome = 'not_ready';
          return;
        }
        final results = (jsonDecode(task.resultsJson) as List)
            .cast<Map<String, dynamic>>();
        if (results.isEmpty) {
          outcome = 'not_ready';
          return;
        }
        final items = results
            .map(
              (p) => StoryRecord(
                storyKey: '${task.taskKey}_${p['qid']}',
                taskKey: task.taskKey,
                title: p['title'],
                latitude: (p['latitude'] as num).toDouble(),
                longitude: (p['longitude'] as num).toDouble(),
                text: storyText(p),
                sourceUrl: p['source'],
                sourceLabel: switch (p['sourceMode']) {
                  'wikipedia_only' => 'Wikipedia contributors · CC BY-SA 4.0',
                  'institutional_live' => 'UNESCO World Heritage Centre',
                  'archival_reference' => 'Curated historical reference',
                  _ => 'Wikidata · CC0',
                },
                sourceKind:
                    const {
                      'snapshot',
                      'archival_reference',
                    }.contains(p['sourceMode'])
                    ? 'sample'
                    : 'live',
                reviewStatus: 'approved',
                consent: true,
                createdAt: DateTime.now().toUtc(),
              ),
            )
            .toList();
        await StoryRecord.db.insert(
          session,
          items,
          transaction: tx,
          ignoreConflicts: true,
        );
        outcome = 'written';
      });
      if (outcome == 'not_ready') {
        return jsonResult({
          'error': 'This task is not awaiting approval.',
        }, 409);
      }
      if (outcome == 'missing') {
        return jsonResult({'error': 'Task not found.'}, 404);
      }
      // Read back after commit, independently of the write response.
      final fresh = (await DiscoveryTask.db.findById(session, owner.id!))!;
      final expected = (jsonDecode(fresh.resultsJson) as List)
          .cast<Map<String, dynamic>>();
      final saved = await StoryRecord.db.find(
        session,
        where: (t) =>
            t.taskKey.equals(key) &
            (t.sourceKind.equals('live') | t.sourceKind.equals('sample')),
        limit: 10,
      );
      final verified =
          expected.isNotEmpty &&
          expected.every(
            (p) => saved.any(
              (s) =>
                  s.storyKey == '${key}_${p['qid']}' &&
                  s.sourceUrl == p['source'] &&
                  s.latitude == (p['latitude'] as num).toDouble() &&
                  s.longitude == (p['longitude'] as num).toDouble(),
            ),
          );
      if (!verified) {
        return jsonResult({
          'error': 'Read-back verification failed. Retry safely.',
        }, 500);
      }
      if (fresh.status != 'completed') {
        final events = jsonDecode(fresh.eventsJson) as List;
        events.add({
          'time': DateTime.now().toUtc().toIso8601String(),
          'phase': 'verify',
          'title': 'Saved and independently read back',
          'detail':
              '${expected.length} of ${expected.length} records matched their source URLs and coordinates in PostgreSQL.',
          'level': 'success',
          'simulated': false,
        });
        fresh.eventsJson = jsonEncode(events);
        fresh.status = 'completed';
        fresh.updatedAt = DateTime.now().toUtc();
        await DiscoveryTask.db.updateRow(session, fresh);
      }
      return jsonResult(await taskView(session, fresh));
    } on RequestTooLarge {
      return jsonResult({'error': 'Request body is too large.'}, 413);
    } on InputError catch (e) {
      return jsonResult({'error': e.message}, 400);
    } catch (e) {
      session.log('Approval failed: ${e.runtimeType}', level: LogLevel.warning);
      return jsonResult({
        'error': 'Could not save; no unverified success was reported.',
      }, 500);
    }
  }
}

// Accept a small JPEG, decode it with a pixel cap and re-encode without EXIF.
// User-provided filenames and metadata are never used as storage paths.
Uint8List sanitizeCommunityJpeg(Object? raw) {
  if (raw is! String || raw.length > 220000) {
    throw InputError('Photo is too large.');
  }
  try {
    final bytes = base64Decode(raw);
    if (bytes.length < 4 ||
        bytes.length > 160 * 1024 ||
        bytes[0] != 0xff ||
        bytes[1] != 0xd8) {
      throw InputError('Photo must be a JPEG under 160 KiB after compression.');
    }
    final decoder = img.JpegDecoder(maxPixels: 4000000);
    final info = decoder.startDecode(bytes);
    if (info == null ||
        info.width < 1 ||
        info.height < 1 ||
        info.width > 2000 ||
        info.height > 2000) {
      throw InputError('Photo dimensions must be at most 2000 × 2000.');
    }
    final picture = decoder.decodeFrame(0);
    if (picture == null) throw InputError('Photo could not be decoded.');
    picture.exif = img.ExifData();
    picture.iccProfile = null;
    picture.textData = null;
    final safe = Uint8List.fromList(img.encodeJpg(picture, quality: 70));
    if (safe.length > 240 * 1024) {
      throw InputError('Compressed photo is too large.');
    }
    return safe;
  } on InputError {
    rethrow;
  } catch (_) {
    throw InputError('Photo could not be decoded as a JPEG.');
  }
}

/// Accept only a short, mono PCM WAV. Unknown RIFF chunks are discarded so
/// uploaded file metadata is not retained; spoken content is not anonymised.
Uint8List sanitizeCommunityWav(Object? raw) {
  if (raw is! String || raw.length > 230000) {
    throw InputError('Voice note is too large.');
  }
  try {
    final bytes = base64Decode(raw);
    if (bytes.length < 44 || bytes.length > 170000) {
      throw InputError('Voice note must be a WAV of at most 10 seconds.');
    }
    final data = ByteData.sublistView(bytes);
    String tag(int offset) => ascii.decode(bytes.sublist(offset, offset + 4));
    if (tag(0) != 'RIFF' ||
        tag(8) != 'WAVE' ||
        data.getUint32(4, Endian.little) + 8 != bytes.length) {
      throw InputError('Voice note is not a complete WAV file.');
    }
    var offset = 12;
    var foundFormat = false;
    Uint8List? samples;
    while (offset + 8 <= bytes.length) {
      final id = tag(offset);
      final length = data.getUint32(offset + 4, Endian.little);
      final start = offset + 8;
      final end = start + length;
      if (end > bytes.length) throw InputError('Truncated WAV chunk.');
      if (id == 'fmt ') {
        if (foundFormat ||
            length < 16 ||
            data.getUint16(start, Endian.little) != 1 ||
            data.getUint16(start + 2, Endian.little) != 1 ||
            data.getUint32(start + 4, Endian.little) != 8000 ||
            data.getUint32(start + 8, Endian.little) != 16000 ||
            data.getUint16(start + 12, Endian.little) != 2 ||
            data.getUint16(start + 14, Endian.little) != 16) {
          throw InputError('Use mono 8 kHz 16-bit PCM WAV audio.');
        }
        foundFormat = true;
      } else if (id == 'data') {
        if (samples != null || length < 2 || length > 160000 || length.isOdd) {
          throw InputError('Voice note must be at most 10 seconds.');
        }
        samples = Uint8List.sublistView(bytes, start, end);
      }
      offset = end + (length.isOdd ? 1 : 0);
      if (offset > bytes.length) throw InputError('Truncated WAV padding.');
    }
    if (!foundFormat || samples == null || offset != bytes.length) {
      throw InputError('Voice note is missing audio samples.');
    }
    final safe = Uint8List(44 + samples.length);
    final header = ByteData.sublistView(safe);
    void writeTag(int at, String value) =>
        safe.setRange(at, at + 4, ascii.encode(value));
    writeTag(0, 'RIFF');
    header.setUint32(4, 36 + samples.length, Endian.little);
    writeTag(8, 'WAVE');
    writeTag(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, 8000, Endian.little);
    header.setUint32(28, 16000, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    writeTag(36, 'data');
    header.setUint32(40, samples.length, Endian.little);
    safe.setRange(44, safe.length, samples);
    return safe;
  } on InputError {
    rethrow;
  } catch (_) {
    throw InputError('Voice note could not be decoded as a WAV.');
  }
}

Future<void> storePrivateAndVerify(
  Session session,
  String path,
  Uint8List bytes,
  String contentType,
  List<String> stored,
) async {
  await session.storage.storeFile(
    storageId: 'private',
    path: path,
    byteData: ByteData.sublistView(bytes),
    options: StoreFileOptions(
      preventOverwrite: true,
      metadata: FileMetadata(contentType: contentType),
    ),
  );
  stored.add(path);
  final saved = await session.storage.retrieveFile(
    storageId: 'private',
    path: path,
  );
  final savedBytes = saved.buffer.asUint8List(
    saved.offsetInBytes,
    saved.lengthInBytes,
  );
  if (base64Encode(savedBytes) != base64Encode(bytes)) {
    throw StateError('Media read-back mismatch');
  }
}

class ContributionRoute extends Route {
  ContributionRoute() : super(methods: {Method.post});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (!limit(request)) {
      return jsonResult({
        'error': 'Too many requests. Please wait a minute.',
      }, 429);
    }
    try {
      final body = await readJson(request, maxLength: 470000);
      final taskKey = body['taskKey'];
      if (taskKey is! String) throw InputError('Task is required.');
      final task = await owned(session, taskKey, request);
      if (task == null) {
        return jsonResult({'error': 'Task not found or access denied.'}, 404);
      }
      if (task.status != 'awaiting_approval' && task.status != 'completed') {
        throw InputError('Wait for the research results first.');
      }
      if (body['consent'] != true) {
        throw InputError(
          'Permission to submit your own story and media is required.',
        );
      }
      final qid = cleanText(body['qid'], label: 'Place', max: 40);
      final text = cleanText(body['text'], label: 'Story', min: 20, max: 800);
      final url = cleanText(body['sourceUrl'], label: 'Source URL', max: 500);
      if (!validSourceUrl(url)) {
        throw InputError('Provide a public-looking HTTPS source URL.');
      }
      final results = (jsonDecode(task.resultsJson) as List)
          .cast<Map<String, dynamic>>();
      final matches = results.where((p) => p['qid'] == qid);
      if (matches.isEmpty) throw InputError('Choose a place from this task.');
      final place = matches.first;
      Uint8List? imageBytes;
      String? imageAlt;
      if (body['photoBase64'] != null) {
        imageBytes = sanitizeCommunityJpeg(body['photoBase64']);
        imageAlt = cleanText(
          body['photoAlt'],
          label: 'Photo description',
          min: 3,
          max: 120,
        );
      }
      Uint8List? audioBytes;
      String? transcript;
      if (body['audioBase64'] != null) {
        audioBytes = sanitizeCommunityWav(body['audioBase64']);
        transcript = cleanText(
          body['audioTranscript'],
          label: 'Voice note transcript',
          min: 3,
          max: 800,
        );
      }
      final storyKey = randomToken(18);
      final imagePath = imageBytes == null
          ? null
          : 'community/$storyKey/photo.jpg';
      final audioPath = audioBytes == null
          ? null
          : 'community/$storyKey/voice.wav';
      final stored = <String>[];
      try {
        if (imageBytes != null && imagePath != null) {
          await storePrivateAndVerify(
            session,
            imagePath,
            imageBytes,
            'image/jpeg',
            stored,
          );
        }
        if (audioBytes != null && audioPath != null) {
          await storePrivateAndVerify(
            session,
            audioPath,
            audioBytes,
            'audio/wav',
            stored,
          );
        }
        final s = await StoryRecord.db.insertRow(
          session,
          StoryRecord(
            storyKey: storyKey,
            taskKey: task.taskKey,
            title: place['title'],
            latitude: (place['latitude'] as num).toDouble(),
            longitude: (place['longitude'] as num).toDouble(),
            text: text,
            sourceUrl: url,
            sourceLabel: communityContextMatches(place, url)
                ? _contextMatched
                : _contextPending,
            sourceKind: 'community',
            reviewStatus: 'pending',
            consent: true,
            mediaPath: imagePath,
            mediaAlt: imageAlt,
            audioPath: audioPath,
            audioTranscript: transcript,
            createdAt: DateTime.now().toUtc(),
          ),
        );
        return jsonResult({
          'story': publicStory(s),
          'message': 'Saved for moderator review; not public.',
        }, 201);
      } catch (_) {
        for (final path in stored) {
          try {
            await session.storage.deleteFile(storageId: 'private', path: path);
          } catch (_) {
            // Operator cleanup may be needed after a partial failure.
          }
        }
        rethrow;
      }
    } on RequestTooLarge {
      return jsonResult({'error': 'Request body is too large.'}, 413);
    } on InputError catch (e) {
      return jsonResult({'error': e.message}, 400);
    } catch (e) {
      session.log(
        'Contribution failed: ${e.runtimeType}',
        level: LogLevel.warning,
      );
      return jsonResult({'error': 'Could not save contribution.'}, 500);
    }
  }
}

/// The task owner can withdraw a contribution. Text is retained in the private
/// task history; a successful withdrawal removes stored photo and audio.
class ContributionWithdrawRoute extends Route {
  ContributionWithdrawRoute() : super(methods: {Method.delete});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (!limit(request)) {
      return jsonResult({
        'error': 'Too many requests. Please wait a minute.',
      }, 429);
    }
    final key = request.pathParameters.raw[#storyKey] ?? '';
    final item = await StoryRecord.db.findFirstRow(
      session,
      where: (t) => t.storyKey.equals(key),
    );
    if (item == null ||
        item.sourceKind != 'community' ||
        await owned(session, item.taskKey, request) == null) {
      return jsonResult({
        'error': 'Contribution not found or access denied.',
      }, 404);
    }
    try {
      await session.db.transaction((tx) async {
        final locked = await StoryRecord.db.findById(
          session,
          item.id!,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (locked == null) throw StateError('Contribution missing');
        locked.reviewStatus = 'withdrawn';
        await StoryRecord.db.updateRow(session, locked, transaction: tx);
      });
      final fresh = await StoryRecord.db.findById(session, item.id!);
      if (fresh == null || fresh.reviewStatus != 'withdrawn') {
        throw StateError('Withdrawal read-back failed');
      }
      var deletionFailed = false;
      // Media are deleted after unpublishing. Per-path row locks prevent two
      // concurrent withdrawals from restoring a stale media path.
      for (final path in [
        fresh.mediaPath,
        fresh.audioPath,
      ].whereType<String>()) {
        try {
          try {
            if (await session.storage.fileExists(
              storageId: 'private',
              path: path,
            )) {
              await session.storage.deleteFile(
                storageId: 'private',
                path: path,
              );
            }
          } catch (_) {
            // Another withdrawal may have deleted it concurrently.
            if (await session.storage.fileExists(
              storageId: 'private',
              path: path,
            )) {
              rethrow;
            }
          }
          if (await session.storage.fileExists(
            storageId: 'private',
            path: path,
          )) {
            throw StateError('Media still exists');
          }
          await session.db.transaction((tx) async {
            final locked = await StoryRecord.db.findById(
              session,
              item.id!,
              transaction: tx,
              lockMode: LockMode.forUpdate,
            );
            if (locked == null || locked.reviewStatus != 'withdrawn') {
              throw StateError('Withdrawal changed unexpectedly');
            }
            if (locked.mediaPath == path) locked.mediaPath = null;
            if (locked.audioPath == path) locked.audioPath = null;
            await StoryRecord.db.updateRow(session, locked, transaction: tx);
          });
        } catch (_) {
          // Keep a failed path so either the owner or an operator can retry.
          deletionFailed = true;
        }
      }
      if (deletionFailed) {
        return jsonResult({
          'error': 'Story withdrawn, but media deletion needs a retry.',
          'withdrawn': true,
          'mediaDeleted': false,
        }, 503);
      }
      return jsonResult({
        'withdrawn': true,
        'mediaDeleted': true,
        'message':
            'Withdrawn from public view; text and transcripts remain in private task history.',
      });
    } catch (e) {
      session.log(
        'Withdrawal failed: ${e.runtimeType}',
        level: LogLevel.warning,
      );
      return jsonResult({
        'error': 'Could not verify withdrawal; please retry.',
      }, 500);
    }
  }
}

/// Media always stays in private Serverpod storage. Pending images are visible
/// only to the task owner or moderator; approved images are deliberately public.
class StoryMediaRoute extends Route {
  final bool audio;
  StoryMediaRoute({this.audio = false});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    final key = request.pathParameters.raw[#storyKey] ?? '';
    if (!RegExp(r'^[A-Za-z0-9_-]{12,60}$').hasMatch(key)) {
      return jsonResult({'error': 'Image not found.'}, 404);
    }
    final story = await StoryRecord.db.findFirstRow(
      session,
      where: (t) => t.storyKey.equals(key),
    );
    if (story == null || (audio ? story.audioPath : story.mediaPath) == null) {
      return jsonResult({'error': 'Media not found.'}, 404);
    }
    if (story.reviewStatus != 'approved' &&
        !curatorAllowed(request) &&
        await owned(session, story.taskKey, request) == null) {
      return jsonResult({'error': 'Image not found.'}, 404);
    }
    try {
      final data = await session.storage.retrieveFile(
        storageId: 'private',
        path: (audio ? story.audioPath : story.mediaPath)!,
      );
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      return Response(
        200,
        body: Body.fromData(
          bytes,
          mimeType: MimeType.parse(audio ? 'audio/wav' : 'image/jpeg'),
        ),
        headers: Headers.build((h) {
          h['Cache-Control'] = ['no-store'];
          h['X-Content-Type-Options'] = ['nosniff'];
        }),
      );
    } catch (_) {
      return jsonResult({'error': 'Media unavailable.'}, 404);
    }
  }
}

bool curatorAllowed(Request request) {
  final configured = Platform.environment['NISHAAN_CURATOR_KEY'] ?? '';
  final provided = header(request, 'X-Curator-Key');
  return configured.length >= 24 &&
      provided.isNotEmpty &&
      constantEquals(digest(configured), digest(provided));
}

class ModerationRoute extends Route {
  final bool review;
  ModerationRoute(this.review)
    : super(methods: review ? {Method.post} : {Method.get});
  @override
  Future<Result> handleCall(Session session, Request request) async {
    if (!limit(request)) {
      return jsonResult({
        'error': 'Too many requests. Please wait a minute.',
      }, 429);
    }
    if (!curatorAllowed(request)) {
      return jsonResult({
        'error': 'Moderator access denied or not configured.',
      }, 403);
    }
    if (!review) {
      final rows = await StoryRecord.db.find(
        session,
        where: (t) =>
            t.sourceKind.equals('community') & t.reviewStatus.equals('pending'),
        orderBy: (t) => t.createdAt,
        limit: 50,
      );
      return jsonResult({'stories': rows.map(publicStory).toList()});
    }
    try {
      final body = await readJson(request);
      if (body['approve'] != true) {
        throw InputError('Explicit approval is required.');
      }
      if (body['sourceReviewed'] != null && body['sourceReviewed'] is! bool) {
        throw InputError('Source review must be true or false.');
      }
      final key = request.pathParameters.raw[#storyKey] ?? '';
      final item = await StoryRecord.db.findFirstRow(
        session,
        where: (t) => t.storyKey.equals(key),
      );
      if (item == null || item.sourceKind != 'community' || !item.consent) {
        return jsonResult({'error': 'Contribution not found.'}, 404);
      }
      var outcome = '';
      await session.db.transaction((tx) async {
        final locked = await StoryRecord.db.findById(
          session,
          item.id!,
          transaction: tx,
          lockMode: LockMode.forUpdate,
        );
        if (locked == null) {
          outcome = 'missing';
          return;
        }
        if (locked.reviewStatus == 'withdrawn') {
          outcome = 'withdrawn';
          return;
        }
        if (locked.reviewStatus != 'pending' &&
            locked.reviewStatus != 'approved') {
          outcome = 'not_pending';
          return;
        }
        locked.reviewStatus = 'approved';
        if (body['sourceReviewed'] == true) {
          locked.sourceLabel = _sourceReviewed;
        }
        await StoryRecord.db.updateRow(session, locked, transaction: tx);
        outcome = 'approved';
      });
      if (outcome == 'withdrawn' || outcome == 'not_pending') {
        return jsonResult({
          'error': 'This contribution cannot be approved.',
        }, 409);
      }
      if (outcome == 'missing') {
        return jsonResult({'error': 'Contribution not found.'}, 404);
      }
      final check = await StoryRecord.db.findById(session, item.id!);
      if (check?.reviewStatus != 'approved') {
        return jsonResult({'error': 'Verification failed.'}, 500);
      }
      return jsonResult({'story': publicStory(check!)});
    } on RequestTooLarge {
      return jsonResult({'error': 'Request body is too large.'}, 413);
    } on InputError catch (e) {
      return jsonResult({'error': e.message}, 400);
    }
  }
}
