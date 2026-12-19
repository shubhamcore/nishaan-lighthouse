import 'dart:io';
import 'package:serverpod_cloud_storage/serverpod_cloud_storage.dart';
import 'src/generated/serverpod.dart';
import 'src/nishaan/agent.dart';
import 'src/nishaan/routes.dart';

/// Serverpod hosts the website, JSON routes, agent state and PostgreSQL records.
void run(List<String> args) async {
  final pod = Serverpod(args);
  pod.webServer.addRoute(InfoRoute('health'), '/api/health');
  pod.webServer.addRoute(InfoRoute('catalog'), '/api/catalog');
  pod.webServer.addRoute(InfoRoute('stories'), '/api/stories');
  pod.webServer.addRoute(TaskCreateRoute(), '/api/tasks');
  pod.webServer.addRoute(TaskDetailRoute(), '/api/tasks/:taskKey');
  pod.webServer.addRoute(TaskApproveRoute(), '/api/tasks/:taskKey/approve');
  pod.webServer.addRoute(ContributionRoute(), '/api/contributions');
  pod.webServer.addRoute(
    ContributionWithdrawRoute(),
    '/api/contributions/:storyKey',
  );
  pod.webServer.addRoute(StoryMediaRoute(), '/api/media/:storyKey');
  pod.webServer.addRoute(StoryMediaRoute(audio: true), '/api/audio/:storyKey');
  pod.webServer.addRoute(ModerationRoute(false), '/api/moderation');
  pod.webServer.addRoute(ModerationRoute(true), '/api/moderation/:storyKey');
  // This is a single document with hash navigation; no SPA fallback is needed.
  // A global 404-to-index fallback would mask JSON API authorization failures.
  pod.webServer.addRoute(StaticRoute.file(File('web/site/index.html')), '/');
  pod.webServer.addRoute(StaticRoute.directory(Directory('web/site')), '/');
  pod.addCloudStorage(
    await ServerpodCloudProvider.private(
      fallback: () => DatabaseCloudStorage('private'),
    ),
  );
  pod.addCloudStorage(
    await ServerpodCloudProvider.public(
      fallback: () => DatabaseCloudStorage('public'),
    ),
  );
  await pod.start();
  startResearchRecovery(pod);
}
