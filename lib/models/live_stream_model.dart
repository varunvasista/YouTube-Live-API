class LiveStreamModel {
  final String title;
  final String videoId;
  final String thumbnail;
  final bool isLive;
  final String viewerCount;
  final String description;
  final String channelId;
  final String channelName;
  final String liveStartTime;
  final String youtubeUrl;

  LiveStreamModel({
    required this.title,
    required this.videoId,
    required this.thumbnail,
    required this.isLive,
    required this.viewerCount,
    required this.description,
    required this.channelId,
    required this.channelName,
    required this.liveStartTime,
    required this.youtubeUrl,
  });

  factory LiveStreamModel.fromJson(
      Map<String, dynamic> json,
      String videoId) {
    return LiveStreamModel(
      title: json["snippet"]?["title"] ?? "",
      videoId: videoId,
      thumbnail:
          json["snippet"]?["thumbnails"]?["high"]?["url"] ??
          json["snippet"]?["thumbnails"]?["medium"]?["url"] ??
          json["snippet"]?["thumbnails"]?["default"]?["url"] ??
          'https://img.youtube.com/vi/$videoId/maxresdefault.jpg',
      isLive: true,
      viewerCount:
          json["liveStreamingDetails"]?["concurrentViewers"]
                  ?.toString() ??
              "0",
      description: json["snippet"]?["description"] ?? "",
      channelId: json["snippet"]?["channelId"] ?? "",
      channelName: json["snippet"]?["channelTitle"] ?? "",
      liveStartTime: json["liveStreamingDetails"]?["actualStartTime"] ?? "",
      youtubeUrl: "https://www.youtube.com/watch?v=$videoId",
    );
  }

  factory LiveStreamModel.fromFirestore(Map<String, dynamic> map) {
    return LiveStreamModel(
      title: map["title"] ?? "",
      videoId: map["videoId"] ?? "",
      thumbnail: map["thumbnail"] ?? "",
      isLive: map["status"] == "live",
      viewerCount: map["viewerCount"]?.toString() ?? "0",
      description: map["description"] ?? "",
      channelId: map["channelId"] ?? "",
      channelName: map["channelName"] ?? "",
      liveStartTime: map["liveStartTime"] ?? "",
      youtubeUrl: map["youtubeUrl"] ?? "https://www.youtube.com/watch?v=${map["videoId"]}",
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      "videoId": videoId,
      "title": title,
      "description": description,
      "thumbnail": thumbnail,
      "channelId": channelId,
      "channelName": channelName,
      "liveStartTime": liveStartTime,
      "viewerCount": int.tryParse(viewerCount) ?? 0,
      "status": isLive ? "live" : "ended",
      "youtubeUrl": youtubeUrl,
    };
  }
}