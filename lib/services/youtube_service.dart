import 'package:dio/dio.dart';

import '../core/constants.dart';
import '../models/live_stream_model.dart';

class YoutubeService {
  final Dio dio = Dio();
  Future<String?> getChannelId(
  String channelName,
) async {
  try {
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

    final items = response.data["items"];

    if (items.isEmpty) {
      return null;
    }

    return items[0]["id"]["channelId"];
  } catch (e) {
    throw Exception(
      "Failed to find channel",
    );
  }
}
  Future<String?> getLiveVideoId(
      String channelId) async {
    try {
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
          "Failed to check live status: $e");
    }
  }

  Future<LiveStreamModel?> getLiveDetails(
      String channelId) async {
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

      if (items == null || items.isEmpty) {
        return null;
      }

      return LiveStreamModel.fromJson(
          items[0], videoId);
    } catch (e) {
      throw Exception(
          "Failed to fetch live details: $e");
    }
  }
}