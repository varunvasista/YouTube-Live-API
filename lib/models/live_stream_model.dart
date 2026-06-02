class LiveStreamModel {
  final String title;
  final String videoId;
  final String thumbnail;
  final bool isLive;
  final String viewerCount;

  LiveStreamModel({
    required this.title,
    required this.videoId,
    required this.thumbnail,
    required this.isLive,
    required this.viewerCount,
  });

  factory LiveStreamModel.fromJson(
      Map<String, dynamic> json,
      String videoId) {
    return LiveStreamModel(
      title: json["snippet"]["title"] ?? "",
      videoId: videoId,
      thumbnail:
'https://img.youtube.com/vi/$videoId/maxresdefault.jpg',
      isLive: true,
      viewerCount:
          json["liveStreamingDetails"]?["concurrentViewers"]
                  ?.toString() ??
              "N/A",
    );
  }
}