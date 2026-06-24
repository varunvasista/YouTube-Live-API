import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_live_checker/models/upcoming_stream_model.dart';

void main() {
  group('UpcomingStreamModel Tests', () {
    test('fromJson should parse API payload correctly', () {
      final apiJson = {
        "id": "test_video_id",
        "snippet": {
          "title": "Test Title",
          "description": "Test Description",
          "channelId": "test_channel_id",
          "channelTitle": "Test Channel Name",
          "thumbnails": {
            "high": {"url": "https://example.com/high.jpg"},
            "medium": {"url": "https://example.com/medium.jpg"},
            "default": {"url": "https://example.com/default.jpg"}
          }
        },
        "liveStreamingDetails": {
          "scheduledStartTime": "2026-06-25T10:00:00Z"
        }
      };

      final model = UpcomingStreamModel.fromJson(apiJson);

      expect(model.videoId, 'test_video_id');
      expect(model.title, 'Test Title');
      expect(model.description, 'Test Description');
      expect(model.channelId, 'test_channel_id');
      expect(model.channelName, 'Test Channel Name');
      expect(model.thumbnail, 'https://example.com/high.jpg');
      expect(model.scheduledTime, '2026-06-25T10:00:00Z');
    });

    test('toFirestoreMap should convert model to Firestore map correctly', () {
      final model = UpcomingStreamModel(
        videoId: 'test_video_id',
        title: 'Test Title',
        description: 'Test Description',
        thumbnail: 'https://example.com/high.jpg',
        scheduledTime: '2026-06-25T10:00:00Z',
        channelId: 'test_channel_id',
        channelName: 'Test Channel Name',
      );

      final map = model.toFirestoreMap();

      expect(map['videoId'], 'test_video_id');
      expect(map['title'], 'Test Title');
      expect(map['description'], 'Test Description');
      expect(map['thumbnail'], 'https://example.com/high.jpg');
      expect(map['scheduledTime'], '2026-06-25T10:00:00Z');
      expect(map['channelId'], 'test_channel_id');
      expect(map['channelName'], 'Test Channel Name');
      expect(map['status'], 'upcoming');
    });

    test('fromFirestore should convert Firestore map to model correctly', () {
      final map = {
        'videoId': 'test_video_id',
        'title': 'Test Title',
        'description': 'Test Description',
        'thumbnail': 'https://example.com/high.jpg',
        'scheduledTime': '2026-06-25T10:00:00Z',
        'channelId': 'test_channel_id',
        'channelName': 'Test Channel Name',
        'status': 'upcoming'
      };

      final model = UpcomingStreamModel.fromFirestore(map);

      expect(model.videoId, 'test_video_id');
      expect(model.title, 'Test Title');
      expect(model.description, 'Test Description');
      expect(model.thumbnail, 'https://example.com/high.jpg');
      expect(model.scheduledTime, '2026-06-25T10:00:00Z');
      expect(model.channelId, 'test_channel_id');
      expect(model.channelName, 'Test Channel Name');
    });
  });
}
