import 'package:dio/dio.dart';
import '../models/channel_model.dart';
import '../core/constants.dart';
import '../models/live_stream_model.dart';
import '../models/upcoming_stream_model.dart';

class YoutubeService {
  final Dio dio = Dio();

  /// Get Channel ID from channel name
  Future<String?> getChannelId(
  String channelName,
) async {
  try {
    print("STEP 1: Searching channel");

    final response = await dio.get(
      Constants.searchUrl,
      queryParameters: {
        "part": "snippet",
        "q": channelName,
        "type": "channel",
        "maxResults": 1,
        "key": Constants.apiKey,
      },
    );

    print("CHANNEL RESPONSE RECEIVED");
    print(response.data);

    final items = response.data["items"];

    if (items == null || items.isEmpty) {
      print("NO CHANNEL FOUND");
      return null;
    }

    print(
      "CHANNEL ID => ${items[0]["id"]["channelId"]}",
    );

    return items[0]["id"]["channelId"];
  } catch (e) {
    print("CHANNEL ERROR => $e");

    if (e is DioException) {
      print(
        "STATUS => ${e.response?.statusCode}",
      );
      print(
        "DATA => ${e.response?.data}",
      );
    }

    rethrow;
  }
}
  Future<ChannelModel?> getChannelDetails(
  String channelId,
) async {
  try {
    final response = await dio.get(
      "https://www.googleapis.com/youtube/v3/channels",
      queryParameters: {
        "part": "snippet,statistics",
        "id": channelId,
        "key": Constants.apiKey,
      },
    );

    final items = response.data["items"];

    if (items == null || items.isEmpty) {
      return null;
    }

    return ChannelModel.fromJson(items[0]);
  } catch (e) {
    throw Exception(
      "Failed to fetch channel details: $e",
    );
  }
}
  /// Get currently LIVE video ID
  Future<String?> getLiveVideoId(
    String channelId,
  ) async {
    try {
      print("STEP 2: Checking live streams");
      final response = await dio.get(
        Constants.searchUrl,
        queryParameters: {
          "part": "snippet",
          "channelId": channelId,
          "eventType": "live",
          "type": "video",
          "key": Constants.apiKey,
        },
      );

      final items = response.data["items"];

      if (items == null || items.isEmpty) {
        return null;
      }

      return items[0]["id"]["videoId"];
    } catch (e) {
      throw Exception(
        "Failed to check live status: $e",
      );
    }
  }

  /// Get Live Stream Details
  Future<LiveStreamModel?> getLiveDetails(
    String channelId,
  ) async {
    try {
      final videoId =
          await getLiveVideoId(channelId);

      if (videoId == null) {
        return null;
      }

      final response = await dio.get(
        Constants.videosUrl,
        queryParameters: {
          "part":
              "snippet,liveStreamingDetails",
          "id": videoId,
          "key": Constants.apiKey,
        },
      );

      final items = response.data["items"];

      if (items == null ||
          items.isEmpty) {
        return null;
      }

      return LiveStreamModel.fromJson(
        items[0],
        videoId,
      );
    } catch (e) {
      throw Exception(
        "Failed to fetch live details: $e",
      );
    }
  }

  /// Get Upcoming Scheduled Streams
  Future<List<UpcomingStreamModel>> getUpcomingStreams(
  String channelId,
) async {
  try {
    final searchResponse = await dio.get(
      Constants.searchUrl,
      queryParameters: {
        "part": "snippet",
        "channelId": channelId,
        "eventType": "upcoming",
        "type": "video",
        "maxResults": 10,
        "key": Constants.apiKey,
      },
    );

    final searchItems = searchResponse.data["items"];

    if (searchItems == null || searchItems.isEmpty) {
      return [];
    }

    final videoIds = searchItems
        .map<String>((e) => e["id"]["videoId"].toString())
        .join(",");

    final detailsResponse = await dio.get(
      Constants.videosUrl,
      queryParameters: {
        "part": "snippet,liveStreamingDetails",
        "id": videoIds,
        "key": Constants.apiKey,
      },
    );

    final detailsItems = detailsResponse.data["items"];

    if (detailsItems == null || detailsItems.isEmpty) {
      return [];
    }

    return detailsItems
        .map<UpcomingStreamModel>(
          (item) => UpcomingStreamModel.fromJson(item),
        )
        .toList();
  } catch (e) {
    throw Exception(
      "Failed to fetch upcoming streams: $e",
    );
  }
}
}