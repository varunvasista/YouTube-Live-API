import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:youtube_live_checker/services/firestore_service.dart';
import 'package:youtube_live_checker/services/youtube_service.dart';

void main() {
  group('Status Tracking Mapping Logic Tests', () {
    test('upcoming liveBroadcastContent should map to scheduled status', () {
      final details = {
        "id": "video_1",
        "snippet": {
          "liveBroadcastContent": "upcoming",
        },
        "liveStreamingDetails": {
          "scheduledStartTime": "2026-06-25T10:00:00Z",
          "actualStartTime": "",
          "actualEndTime": ""
        }
      };

      final statusInfo = FirestoreService.mapYouTubeDetailsToStatusInfo(details);

      expect(statusInfo["status"], "scheduled");
      expect(statusInfo["scheduledStartTime"], "2026-06-25T10:00:00Z");
      expect(statusInfo["actualStartTime"], "");
      expect(statusInfo["actualEndTime"], "");
    });

    test('live liveBroadcastContent should map to live status', () {
      final details = {
        "id": "video_2",
        "snippet": {
          "liveBroadcastContent": "live",
        },
        "liveStreamingDetails": {
          "scheduledStartTime": "2026-06-25T10:00:00Z",
          "actualStartTime": "2026-06-25T10:05:00Z",
          "actualEndTime": ""
        }
      };

      final statusInfo = FirestoreService.mapYouTubeDetailsToStatusInfo(details);

      expect(statusInfo["status"], "live");
      expect(statusInfo["scheduledStartTime"], "2026-06-25T10:00:00Z");
      expect(statusInfo["actualStartTime"], "2026-06-25T10:05:00Z");
      expect(statusInfo["actualEndTime"], "");
    });

    test('none (or other unrecognized) liveBroadcastContent should map to ended status', () {
      final details = {
        "id": "video_3",
        "snippet": {
          "liveBroadcastContent": "none",
        },
        "liveStreamingDetails": {
          "scheduledStartTime": "2026-06-25T10:00:00Z",
          "actualStartTime": "2026-06-25T10:05:00Z",
          "actualEndTime": "2026-06-25T11:00:00Z"
        }
      };

      final statusInfo = FirestoreService.mapYouTubeDetailsToStatusInfo(details);

      expect(statusInfo["status"], "ended");
      expect(statusInfo["scheduledStartTime"], "2026-06-25T10:00:00Z");
      expect(statusInfo["actualStartTime"], "2026-06-25T10:05:00Z");
      expect(statusInfo["actualEndTime"], "2026-06-25T11:00:00Z");
    });

    test('null details payload (deleted or private video) should map to ended status', () {
      final statusInfo = FirestoreService.mapYouTubeDetailsToStatusInfo(null);

      expect(statusInfo["status"], "ended");
      expect(statusInfo["scheduledStartTime"], "");
      expect(statusInfo["actualStartTime"], "");
      expect(statusInfo["actualEndTime"], "");
    });

    test('missing liveStreamingDetails fields should default to empty strings', () {
      final details = {
        "id": "video_4",
        "snippet": {
          "liveBroadcastContent": "upcoming",
        }
      };

      final statusInfo = FirestoreService.mapYouTubeDetailsToStatusInfo(details);

      expect(statusInfo["status"], "scheduled");
      expect(statusInfo["scheduledStartTime"], "");
      expect(statusInfo["actualStartTime"], "");
      expect(statusInfo["actualEndTime"], "");
    });
  });

  group('YoutubeService API Error Handling Tests', () {
    test('throwIfApiError should throw descriptive Exception on HTTP 429', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: ''),
        response: Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 429,
        ),
      );

      expect(
        () => YoutubeService.throwIfApiError(dioException),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('YouTube API Rate Limit Exceeded (HTTP 429)'),
        )),
      );
    });

    test('throwIfApiError should throw descriptive Exception on HTTP 403', () {
      final dioException = DioException(
        requestOptions: RequestOptions(path: ''),
        response: Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 403,
        ),
      );

      expect(
        () => YoutubeService.throwIfApiError(dioException),
        throwsA(isA<Exception>().having(
          (e) => e.toString(),
          'message',
          contains('YouTube API Quota Limit Exceeded (HTTP 403)'),
        )),
      );
    });

    test('throwIfApiError should not throw on non-DioException or non-429/403 errors', () {
      expect(
        () => YoutubeService.throwIfApiError(Exception('Generic error')),
        returnsNormally,
      );

      final otherDioException = DioException(
        requestOptions: RequestOptions(path: ''),
        response: Response(
          requestOptions: RequestOptions(path: ''),
          statusCode: 500,
        ),
      );
      expect(
        () => YoutubeService.throwIfApiError(otherDioException),
        returnsNormally,
      );
    });
  });
}
