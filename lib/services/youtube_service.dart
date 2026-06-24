import 'package:dio/dio.dart';

import '../core/constants.dart';
import '../models/channel_model.dart';
import '../models/live_stream_model.dart';
import '../models/upcoming_stream_model.dart';
import 'firestore_service.dart';

class YoutubeService {
  final Dio dio = Dio();
  final FirestoreService _firestoreService = FirestoreService();

  /// Throws a clear descriptive error if the API request failed due to rate limits or quota limits.
  static void throwIfApiError(dynamic e) {
    if (e is DioException) {
      final statusCode = e.response?.statusCode;
      if (statusCode == 429) {
        throw Exception("YouTube API Rate Limit Exceeded (HTTP 429). Please wait a while before retrying.");
      }
      if (statusCode == 403) {
        throw Exception("YouTube API Quota Limit Exceeded (HTTP 403). The daily limit for the API key has been reached.");
      }
    }
  }

  /// Helper to perform GET requests with automatic retries and exponential backoff on HTTP 429.
  Future<Response> _getWithRetry(String url, {Map<String, dynamic>? queryParameters}) async {
    int retries = 3;
    Duration delay = const Duration(seconds: 1);
    
    for (int i = 0; i < retries; i++) {
      try {
        return await dio.get(url, queryParameters: queryParameters);
      } catch (e) {
        if (e is DioException && e.response?.statusCode == 429 && i < retries - 1) {
          print("YOUTUBE_SERVICE: Received 429 Too Many Requests. Retrying in ${delay.inSeconds} second(s)...");
          await Future.delayed(delay);
          delay = delay * 2; // Exponential backoff
          continue;
        }
        rethrow;
      }
    }
    throw Exception("Failed to execute request after retries");
  }

  /// Get Channel ID
  Future<String?> getChannelId(
    String channelName,
  ) async {
    try {
      print("STEP 1: Searching channel");

      final response = await _getWithRetry(
       
        Constants.searchUrl,
        queryParameters: {
          "part": "snippet",
          "q": channelName,
          "type": "channel",
          "maxResults": 1,
          "key": Constants.apiKey,
        },
      );
       print("CHANNEL SEARCH RESPONSE");
print(response.data);

      final items = response.data["items"];

      if (items == null || items.isEmpty) {
        print("NO CHANNEL FOUND");
        return null;
      }

      final channelId =
          items[0]["id"]["channelId"];

      print("CHANNEL ID => $channelId");

      return channelId;
    } catch (e) {
      print("CHANNEL ERROR => $e");
      throwIfApiError(e);
      return null;
    }
  }

  /// Channel Details
  Future<ChannelModel?> getChannelDetails(
    String channelId,
  ) async {
    try {
      final response = await _getWithRetry(
        "https://www.googleapis.com/youtube/v3/channels",
        queryParameters: {
          "part": "snippet,statistics",
          "id": channelId,
          "key": Constants.apiKey,
        },
      );
      print("CHANNEL DETAILS RESPONSE");
print(response.data);

      final items = response.data["items"];

      if (items == null ||
          items.isEmpty) {
        return null;
      }

      return ChannelModel.fromJson(
        items[0],
      );
    } catch (e) {
      print(
        "CHANNEL DETAILS ERROR => $e",
      );
      throwIfApiError(e);
      return null;
    }
  }

  /// Live Video IDs
  Future<List<String>>
      getLiveVideoIds(
    String channelId,
  ) async {
    try {
      final response = await _getWithRetry(
        Constants.searchUrl,
        queryParameters: {
          "part": "snippet",
          "channelId": channelId,
          "eventType": "live",
          "type": "video",
          "maxResults": 50,
          "key": Constants.apiKey,
        },
      );
      

      final items = response.data["items"];

      if (items == null) {
        return [];
      }

      return items
          .map<String>(
            (e) => e["id"]["videoId"]
                .toString(),
          )
          .toList();
    } catch (e) {
      print(
        "LIVE VIDEO IDS ERROR => $e",
      );
      throwIfApiError(e);
      return [];
    }
  }

  /// All Live Streams
  Future<List<LiveStreamModel>>
      getLiveStreams(
    String channelId, {
    String? channelName,
  }) async {
    print('========== LIVE STREAM DEBUG ==========');
    print('Channel Name: $channelName');
    print('Channel ID: $channelId');
    try {
      final response = await _getWithRetry(
        Constants.searchUrl,
        queryParameters: {
          "part": "snippet",
          "channelId": channelId,
          "eventType": "live",
          "type": "video",
          "maxResults": 50,
          "key": Constants.apiKey,
        },
      );
      
      print('Raw YouTube Response:');
      print(response.data);

      final searchItems = response.data["items"] as List<dynamic>? ?? [];
      print('Live Items Count: ${searchItems.length}');

      if (searchItems.isEmpty) {
        print('[LIVE] No active live stream found for channel');
        try {
          await _firestoreService.deleteEndedLiveStreams(channelId, []);
        } catch (e) {
          print("Failed to sync ended streams on empty search: $e");
        }
        return [];
      }

      for (final item in searchItems) {
        print('Video ID: ${item["id"]?["videoId"]}');
        print('Title: ${item["snippet"]?["title"]}');
      }

      final videoIdsList = searchItems
          .where((item) => item["id"] != null && item["id"]["videoId"] != null)
          .map<String>((item) => item["id"]["videoId"].toString())
          .toList();

      if (videoIdsList.isEmpty) {
        print('[LIVE] No active live stream found for channel');
        try {
          await _firestoreService.deleteEndedLiveStreams(channelId, []);
        } catch (e) {
          print("Failed to sync ended streams on empty search: $e");
        }
        return [];
      }

      final videoIds = videoIdsList.join(",");

      final detailsResponse = await _getWithRetry(
        Constants.videosUrl,
        queryParameters: {
          "part": "snippet,liveStreamingDetails",
          "id": videoIds,
          "key": Constants.apiKey,
        },
      );

      final detailsItems = detailsResponse.data["items"] as List<dynamic>? ?? [];

      if (detailsItems.isEmpty) {
        print('[LIVE] No active live stream found for channel');
        try {
          await _firestoreService.deleteEndedLiveStreams(channelId, []);
        } catch (e) {
          print("Failed to sync ended streams on empty search: $e");
        }
        return [];
      }

      final streams = detailsItems
          .map<LiveStreamModel>((item) => LiveStreamModel.fromJson(item, item["id"].toString()))
          .toList();

      // Automatically sync live streams to Firestore
      try {
        final activeVideoIds = streams.map((s) => s.videoId).toList();
        print('[LIVE] saveLiveStreams called');
        // Prune ended streams for this channel
        await _firestoreService.deleteEndedLiveStreams(channelId, activeVideoIds);
        // Save current active live streams
        await _firestoreService.saveLiveStreams(streams);
      } catch (e, stackTrace) {
        print('[LIVE ERROR] $e');
        print(stackTrace);
        rethrow;
      }

      return streams;
    } catch (e, stackTrace) {
      print('[LIVE ERROR] $e');
      print(stackTrace);
      throwIfApiError(e);
      rethrow;
    }
  }

  /// Upcoming Streams
  Future<List<UpcomingStreamModel>>
      getUpcomingStreams(
    String channelId,
  ) async {
    try {
      final searchResponse =
          await _getWithRetry(
        Constants.searchUrl,
        queryParameters: {
          "part": "snippet",
          "channelId": channelId,
          "eventType": "upcoming",
          "type": "video",
          "maxResults": 50,
          "key": Constants.apiKey,
        },
      );
  print("UPCOMING SEARCH RESPONSE");
print(searchResponse.data);
      final searchItems =
          searchResponse.data["items"];

      if (searchItems == null ||
          searchItems.isEmpty) {
        return [];
      }

      final videoIds = searchItems
          .map<String>(
            (e) => e["id"]
                    ["videoId"]
                .toString(),
          )
          .join(",");

      final detailsResponse =
          await _getWithRetry(
        Constants.videosUrl,
        queryParameters: {
          "part":
              "snippet,liveStreamingDetails",
          "id": videoIds,
          "key": Constants.apiKey,
        },
      );
print("UPCOMING DETAILS RESPONSE");
print(detailsResponse.data);
      final detailsItems =
          detailsResponse.data["items"];

      if (detailsItems == null ||
          detailsItems.isEmpty) {
        return [];
      }

      final streams = detailsItems
          .map<UpcomingStreamModel>(
            (item) =>
                UpcomingStreamModel
                    .fromJson(
              item,
            ),
          )
          .toList();

      // Automatically sync upcoming streams to Firestore
      try {
        print("YOUTUBE_SERVICE: Fetched ${streams.length} upcoming streams from YouTube API. Initiating Firestore sync...");
        await _firestoreService.saveUpcomingStreams(streams);
        print("YOUTUBE_SERVICE: Firestore sync completed successfully.");
      } catch (e, stackTrace) {
        print("YOUTUBE_SERVICE ERROR: Failed to sync upcoming streams to Firestore: $e");
        print("YOUTUBE_SERVICE ERROR: Stack trace:\n$stackTrace");
      }

      return streams;
    } catch (e) {
      print(
        "UPCOMING STREAM ERROR => $e",
      );
      throwIfApiError(e);
      return [];
    }
  }

  /// Fetch details (snippet, liveStreamingDetails, status) for a list of video IDs in a single request (up to 50 IDs)
  Future<List<Map<String, dynamic>>> fetchVideoDetailsList(List<String> videoIds) async {
    if (videoIds.isEmpty) return [];

    try {
      final idsParam = videoIds.join(",");
      final response = await _getWithRetry(
        Constants.videosUrl,
        queryParameters: {
          "part": "snippet,liveStreamingDetails,status",
          "id": idsParam,
          "key": Constants.apiKey,
        },
      );

      final items = response.data["items"] as List<dynamic>? ?? [];
      return items.cast<Map<String, dynamic>>();
    } catch (e, stackTrace) {
      print("YOUTUBE_SERVICE ERROR: Error fetching video details: $e");
      print(stackTrace);
      throwIfApiError(e);
      rethrow;
    }
  }

  /// Automatically check and update status of scheduled streams stored in Firestore
  Future<void> checkScheduledStreamsStatus() async {
    try {
      await _firestoreService.checkScheduledStreamsStatus(this);
    } catch (e, stackTrace) {
      print("YOUTUBE_SERVICE ERROR: Error checking scheduled streams status: $e");
      print(stackTrace);
      throwIfApiError(e);
      rethrow;
    }
  }
}