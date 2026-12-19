/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class StoryRecord
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  StoryRecord._({
    this.id,
    required this.storyKey,
    required this.taskKey,
    required this.title,
    required this.latitude,
    required this.longitude,
    required this.text,
    required this.sourceUrl,
    required this.sourceLabel,
    required this.sourceKind,
    required this.reviewStatus,
    required this.consent,
    this.mediaPath,
    this.mediaAlt,
    this.audioPath,
    this.audioTranscript,
    required this.createdAt,
  });

  factory StoryRecord({
    int? id,
    required String storyKey,
    required String taskKey,
    required String title,
    required double latitude,
    required double longitude,
    required String text,
    required String sourceUrl,
    required String sourceLabel,
    required String sourceKind,
    required String reviewStatus,
    required bool consent,
    String? mediaPath,
    String? mediaAlt,
    String? audioPath,
    String? audioTranscript,
    required DateTime createdAt,
  }) = _StoryRecordImpl;

  factory StoryRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return StoryRecord(
      id: jsonSerialization['id'] as int?,
      storyKey: jsonSerialization['storyKey'] as String,
      taskKey: jsonSerialization['taskKey'] as String,
      title: jsonSerialization['title'] as String,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      text: jsonSerialization['text'] as String,
      sourceUrl: jsonSerialization['sourceUrl'] as String,
      sourceLabel: jsonSerialization['sourceLabel'] as String,
      sourceKind: jsonSerialization['sourceKind'] as String,
      reviewStatus: jsonSerialization['reviewStatus'] as String,
      consent: _is.BoolJsonExtension.fromJson(jsonSerialization['consent']),
      mediaPath: jsonSerialization['mediaPath'] as String?,
      mediaAlt: jsonSerialization['mediaAlt'] as String?,
      audioPath: jsonSerialization['audioPath'] as String?,
      audioTranscript: jsonSerialization['audioTranscript'] as String?,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = StoryRecordTable();

  static const db = StoryRecordRepository._();

  @override
  int? id;

  String storyKey;

  String taskKey;

  String title;

  double latitude;

  double longitude;

  String text;

  String sourceUrl;

  String sourceLabel;

  String sourceKind;

  String reviewStatus;

  bool consent;

  String? mediaPath;

  String? mediaAlt;

  String? audioPath;

  String? audioTranscript;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [StoryRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  StoryRecord copyWith({
    int? id,
    String? storyKey,
    String? taskKey,
    String? title,
    double? latitude,
    double? longitude,
    String? text,
    String? sourceUrl,
    String? sourceLabel,
    String? sourceKind,
    String? reviewStatus,
    bool? consent,
    String? mediaPath,
    String? mediaAlt,
    String? audioPath,
    String? audioTranscript,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'StoryRecord',
      if (id != null) 'id': id,
      'storyKey': storyKey,
      'taskKey': taskKey,
      'title': title,
      'latitude': latitude,
      'longitude': longitude,
      'text': text,
      'sourceUrl': sourceUrl,
      'sourceLabel': sourceLabel,
      'sourceKind': sourceKind,
      'reviewStatus': reviewStatus,
      'consent': consent,
      if (mediaPath != null) 'mediaPath': mediaPath,
      if (mediaAlt != null) 'mediaAlt': mediaAlt,
      if (audioPath != null) 'audioPath': audioPath,
      if (audioTranscript != null) 'audioTranscript': audioTranscript,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static StoryRecordInclude include() {
    return StoryRecordInclude._();
  }

  static StoryRecordIncludeList includeList({
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    StoryRecordInclude? include,
  }) {
    return StoryRecordIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _StoryRecordImpl extends StoryRecord {
  _StoryRecordImpl({
    int? id,
    required String storyKey,
    required String taskKey,
    required String title,
    required double latitude,
    required double longitude,
    required String text,
    required String sourceUrl,
    required String sourceLabel,
    required String sourceKind,
    required String reviewStatus,
    required bool consent,
    String? mediaPath,
    String? mediaAlt,
    String? audioPath,
    String? audioTranscript,
    required DateTime createdAt,
  }) : super._(
         id: id,
         storyKey: storyKey,
         taskKey: taskKey,
         title: title,
         latitude: latitude,
         longitude: longitude,
         text: text,
         sourceUrl: sourceUrl,
         sourceLabel: sourceLabel,
         sourceKind: sourceKind,
         reviewStatus: reviewStatus,
         consent: consent,
         mediaPath: mediaPath,
         mediaAlt: mediaAlt,
         audioPath: audioPath,
         audioTranscript: audioTranscript,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [StoryRecord]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  StoryRecord copyWith({
    Object? id = _Undefined,
    String? storyKey,
    String? taskKey,
    String? title,
    double? latitude,
    double? longitude,
    String? text,
    String? sourceUrl,
    String? sourceLabel,
    String? sourceKind,
    String? reviewStatus,
    bool? consent,
    Object? mediaPath = _Undefined,
    Object? mediaAlt = _Undefined,
    Object? audioPath = _Undefined,
    Object? audioTranscript = _Undefined,
    DateTime? createdAt,
  }) {
    return StoryRecord(
      id: id is int? ? id : this.id,
      storyKey: storyKey ?? this.storyKey,
      taskKey: taskKey ?? this.taskKey,
      title: title ?? this.title,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      text: text ?? this.text,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceLabel: sourceLabel ?? this.sourceLabel,
      sourceKind: sourceKind ?? this.sourceKind,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      consent: consent ?? this.consent,
      mediaPath: mediaPath is String? ? mediaPath : this.mediaPath,
      mediaAlt: mediaAlt is String? ? mediaAlt : this.mediaAlt,
      audioPath: audioPath is String? ? audioPath : this.audioPath,
      audioTranscript: audioTranscript is String?
          ? audioTranscript
          : this.audioTranscript,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StoryRecordUpdateTable extends _is.UpdateTable<StoryRecordTable> {
  StoryRecordUpdateTable(super.table);

  _is.ColumnValue<String, String> storyKey(String value) => _is.ColumnValue(
    table.storyKey,
    value,
  );

  _is.ColumnValue<String, String> taskKey(String value) => _is.ColumnValue(
    table.taskKey,
    value,
  );

  _is.ColumnValue<String, String> title(String value) => _is.ColumnValue(
    table.title,
    value,
  );

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<String, String> text(String value) => _is.ColumnValue(
    table.text,
    value,
  );

  _is.ColumnValue<String, String> sourceUrl(String value) => _is.ColumnValue(
    table.sourceUrl,
    value,
  );

  _is.ColumnValue<String, String> sourceLabel(String value) => _is.ColumnValue(
    table.sourceLabel,
    value,
  );

  _is.ColumnValue<String, String> sourceKind(String value) => _is.ColumnValue(
    table.sourceKind,
    value,
  );

  _is.ColumnValue<String, String> reviewStatus(String value) => _is.ColumnValue(
    table.reviewStatus,
    value,
  );

  _is.ColumnValue<bool, bool> consent(bool value) => _is.ColumnValue(
    table.consent,
    value,
  );

  _is.ColumnValue<String, String> mediaPath(String? value) => _is.ColumnValue(
    table.mediaPath,
    value,
  );

  _is.ColumnValue<String, String> mediaAlt(String? value) => _is.ColumnValue(
    table.mediaAlt,
    value,
  );

  _is.ColumnValue<String, String> audioPath(String? value) => _is.ColumnValue(
    table.audioPath,
    value,
  );

  _is.ColumnValue<String, String> audioTranscript(String? value) =>
      _is.ColumnValue(
        table.audioTranscript,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class StoryRecordTable extends _is.Table<int?> {
  StoryRecordTable({super.tableRelation}) : super(tableName: 'story_record') {
    updateTable = StoryRecordUpdateTable(this);
    storyKey = _is.ColumnString(
      'storyKey',
      this,
    );
    taskKey = _is.ColumnString(
      'taskKey',
      this,
    );
    title = _is.ColumnString(
      'title',
      this,
    );
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    text = _is.ColumnString(
      'text',
      this,
    );
    sourceUrl = _is.ColumnString(
      'sourceUrl',
      this,
    );
    sourceLabel = _is.ColumnString(
      'sourceLabel',
      this,
    );
    sourceKind = _is.ColumnString(
      'sourceKind',
      this,
    );
    reviewStatus = _is.ColumnString(
      'reviewStatus',
      this,
    );
    consent = _is.ColumnBool(
      'consent',
      this,
    );
    mediaPath = _is.ColumnString(
      'mediaPath',
      this,
    );
    mediaAlt = _is.ColumnString(
      'mediaAlt',
      this,
    );
    audioPath = _is.ColumnString(
      'audioPath',
      this,
    );
    audioTranscript = _is.ColumnString(
      'audioTranscript',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final StoryRecordUpdateTable updateTable;

  late final _is.ColumnString storyKey;

  late final _is.ColumnString taskKey;

  late final _is.ColumnString title;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  late final _is.ColumnString text;

  late final _is.ColumnString sourceUrl;

  late final _is.ColumnString sourceLabel;

  late final _is.ColumnString sourceKind;

  late final _is.ColumnString reviewStatus;

  late final _is.ColumnBool consent;

  late final _is.ColumnString mediaPath;

  late final _is.ColumnString mediaAlt;

  late final _is.ColumnString audioPath;

  late final _is.ColumnString audioTranscript;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    storyKey,
    taskKey,
    title,
    latitude,
    longitude,
    text,
    sourceUrl,
    sourceLabel,
    sourceKind,
    reviewStatus,
    consent,
    mediaPath,
    mediaAlt,
    audioPath,
    audioTranscript,
    createdAt,
  ];
}

class StoryRecordInclude extends _is.IncludeObject {
  StoryRecordInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => StoryRecord.t;
}

class StoryRecordIncludeList extends _is.IncludeList {
  StoryRecordIncludeList._({
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(StoryRecord.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => StoryRecord.t;
}

class StoryRecordRepository {
  const StoryRecordRepository._();

  /// Returns a list of [StoryRecord]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<StoryRecord>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<StoryRecord>(
      where: where?.call(StoryRecord.t),
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [StoryRecord]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `StoryRecord.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<StoryRecord>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<StoryRecord>(
      where: where?.call(StoryRecord.t),
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [StoryRecord] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<StoryRecord?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    int? offset,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<StoryRecord>(
      where: where?.call(StoryRecord.t),
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [StoryRecord] by its [id] or null if no such row exists.
  Future<StoryRecord?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<StoryRecord>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [StoryRecord]s in the list and returns the inserted rows.
  ///
  /// The returned [StoryRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> insert(
    _is.DatabaseSession session,
    List<StoryRecord> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<StoryRecord>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [StoryRecord] and returns the inserted row.
  ///
  /// The returned [StoryRecord] will have its `id` field set.
  Future<StoryRecord> insertRow(
    _is.DatabaseSession session,
    StoryRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<StoryRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [StoryRecord]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [StoryRecord]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> upsert(
    _is.DatabaseSession session,
    List<StoryRecord> rows, {
    required _is.ColumnSelections<StoryRecordTable> conflictColumns,
    _is.ColumnSelections<StoryRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryRecordTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<StoryRecord>(
      rows,
      conflictColumns: conflictColumns(StoryRecord.t),
      updateColumns: updateColumns?.call(StoryRecord.t),
      updateWhere: updateWhere?.call(StoryRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [StoryRecord] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [StoryRecord] will have its `id` field set.
  Future<StoryRecord?> upsertRow(
    _is.DatabaseSession session,
    StoryRecord row, {
    required _is.ColumnSelections<StoryRecordTable> conflictColumns,
    _is.ColumnSelections<StoryRecordTable>? updateColumns,
    _is.WhereExpressionBuilder<StoryRecordTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<StoryRecord>(
      row,
      conflictColumns: conflictColumns(StoryRecord.t),
      updateColumns: updateColumns?.call(StoryRecord.t),
      updateWhere: updateWhere?.call(StoryRecord.t),
      transaction: transaction,
    );
  }

  /// Updates all [StoryRecord]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> update(
    _is.DatabaseSession session,
    List<StoryRecord> rows, {
    _is.ColumnSelections<StoryRecordTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<StoryRecord>(
      rows,
      columns: columns?.call(StoryRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [StoryRecord]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<StoryRecord> updateRow(
    _is.DatabaseSession session,
    StoryRecord row, {
    _is.ColumnSelections<StoryRecordTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<StoryRecord>(
      row,
      columns: columns?.call(StoryRecord.t),
      transaction: transaction,
    );
  }

  /// Updates a single [StoryRecord] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<StoryRecord?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<StoryRecordUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<StoryRecord>(
      id,
      columnValues: columnValues(StoryRecord.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [StoryRecord]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<StoryRecordUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<StoryRecordTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<StoryRecord>(
      columnValues: columnValues(StoryRecord.t.updateTable),
      where: where(StoryRecord.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [StoryRecord]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> delete(
    _is.DatabaseSession session,
    List<StoryRecord> rows, {
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<StoryRecord>(
      rows,
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [StoryRecord].
  Future<StoryRecord> deleteRow(
    _is.DatabaseSession session,
    StoryRecord row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<StoryRecord>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<StoryRecord>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryRecordTable> where,
    _is.OrderByBuilder<StoryRecordTable>? orderBy,
    _is.OrderByListBuilder<StoryRecordTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<StoryRecord>(
      where: where(StoryRecord.t),
      orderBy: orderBy?.call(StoryRecord.t),
      orderByList: orderByList?.call(StoryRecord.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<StoryRecordTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<StoryRecord>(
      where: where?.call(StoryRecord.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [StoryRecord] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<StoryRecordTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<StoryRecord>(
      where: where(StoryRecord.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
