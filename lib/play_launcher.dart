import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'external_video_launcher.dart';
import 'models.dart';
import 'storage.dart';
import 'youtube_service.dart';

/// Dev-only: with DEMO_STREAM_URL, demo videos play this sample stream
/// instead of resolving YouTube (CORS blocks resolution in web previews).
const String kDemoStreamUrl = String.fromEnvironment('DEMO_STREAM_URL');

/// Resolve and launch a library video, recording history first. Shared by the
/// home shelves and the playlist grid so both launch videos identically.
Future<void> playLibraryVideo(
  BuildContext context, {
  required LibraryStore store,
  required LibraryPlaylist playlist,
  required LibraryVideo video,
}) async {
  // Entries with missing metadata still get a normal playback attempt:
  // YouTube supplies no per-entry reason marker for untitled entries, so
  // absence of a title does not establish unavailability. If the stream truly
  // cannot be resolved, the existing error path below says so.
  if (kIsWeb) {
    // The web preview has no Android external-player bridge.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('التشغيل مش متاح في معاينة الويب - بيشتغل على الموبايل'),
      ),
    );
    return;
  }
  final service = YoutubeService();
  try {
    final stream = kDemoStreamUrl.isNotEmpty
        ? (url: kDemoStreamUrl, quality: 'demo')
        : await service.resolvePlayable(video.id);
    await store.recordPlay(
      videoId: video.id,
      title: video.title,
      thumbUrl: video.thumbUrl,
      playlistName: playlist.name,
    );
    if (!context.mounted) return;
    final launched = await launchExternalVideo(stream.url);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('مفيش مشغل فيديو خارجي مناسب على الجهاز'),
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'مش قادرين نشغّل الفيديو ده دلوقتي. يوتيوب ممكن يكون حاجبه مؤقتًا.',
          ),
        ),
      );
    }
  } finally {
    service.close();
  }
}
