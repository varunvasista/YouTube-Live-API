import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_live_checker/models/live_stream_model.dart';

void main() {
  group('LiveStreamModel Tests', () {
    test('fromJson should parse API details payload correctly', () {
      final apiJson = {
        "snippet": {
          "title": "Test Live Stream Title",
          "description": "Test Live Stream Description",
          "channelId": "test_channel_id",
          "channelTitle": "Test Channel Title",
          "thumbnails": {
            "high": {"url": "https://example.com/live_high.jpg"},
            "medium": {"url": "https://example.com/live_medium.jpg"},
            "default": {"url": "https://example.com/live_default.jpg"}
          }
        },
        "liveStreamingDetails": {
          "concurrentViewers": "420",
          "actualStartTime": "2026-06-24T12:00:00Z"
        }
      };

      final model = LiveStreamModel.fromJson(apiJson, 'test_live_video_id');

      expect(model.videoId, 'test_live_video_id');
      expect(model.title, 'Test Live Stream Title');
      expect(model.description, 'Test Live Stream Description');
      expect(model.channelId, 'test_channel_id');
      expect(model.channelName, 'Test Channel Title');
      expect(model.thumbnail, 'https://example.com/live_high.jpg');
      expect(model.isLive, true);
      expect(model.viewerCount, '420');
      expect(model.liveStartTime, '2026-06-24T12:00:00Z');
      expect(model.youtubeUrl, 'https://www.youtube.com/watch?v=test_live_video_id');
    });

    test('toFirestoreMap should convert model to Firestore map correctly', () {
      final model = LiveStreamModel(
        title: 'Test Live Stream Title',
        videoId: 'test_live_video_id',
        thumbnail: 'https://example.com/live_high.jpg',
        isLive: true,
        viewerCount: '420',
        description: 'Test Live Stream Description',
        channelId: 'test_channel_id',
        channelName: 'Test Channel Title',
        liveStartTime: '2026-06-24T12:00:00Z',
        youtubeUrl: 'https://www.youtube.com/watch?v=test_live_video_id',
      );

      final map = model.toFirestoreMap();

      expect(map['videoId'], 'test_live_video_id');
      expect(map['title'], 'Test Live Stream Title');
      expect(map['description'], 'Test Live Stream Description');
      expect(map['thumbnail'], 'https://example.com/live_high.jpg');
      expect(map['channelId'], 'test_channel_id');
      expect(map['channelName'], 'Test Channel Title');
      expect(map['liveStartTime'], '2026-06-24T12:00:00Z');
      expect(map['viewerCount'], 420);
      expect(map['status'], 'live');
      expect(map['youtubeUrl'], 'https://www.youtube.com/watch?v=test_live_video_id');
    });

    test('fromFirestore should convert Firestore map to model correctly', () {
      final map = {
        'videoId': 'test_live_video_id',
        'title': 'Test Live Stream Title',
        'description': 'Test Live Stream Description',
        'thumbnail': 'https://example.com/live_high.jpg',
        'channelId': 'test_channel_id',
        'channelName': 'Test Channel Title',
        'liveStartTime': '2026-06-24T12:00:00Z',
        'viewerCount': 420,
        'status': 'live',
        'youtubeUrl': 'https://www.youtube.com/watch?v=test_live_video_id'
      };

      final model = LiveStreamModel.fromFirestore(map);

      expect(model.videoId, 'test_live_video_id');
      expect(model.title, 'Test Live Stream Title');
      expect(model.description, 'Test Live Stream Description');
      expect(model.thumbnail, 'https://example.com/live_high.jpg');
      expect(model.channelId, 'test_channel_id');
      expect(model.channelName, 'Test Channel Title');
      expect(model.liveStartTime, '2026-06-24T12:00:00Z');
      expect(model.viewerCount, '420');
      expect(model.isLive, true);
      expect(model.youtubeUrl, 'https://www.youtube.com/watch?v=test_live_video_id');
    });
  });
}
