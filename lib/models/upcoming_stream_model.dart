class UpcomingStreamModel {
  final String title;
  final String videoId;
  final String thumbnail;
  final String scheduledTime;

  UpcomingStreamModel({
    required this.title,
    required this.videoId,
    required this.thumbnail,
    required this.scheduledTime,
  });

  factory UpcomingStreamModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return UpcomingStreamModel(
      title: json["snippet"]?["title"] ?? "",
      videoId: json["id"] ?? "",
      thumbnail:
          json["snippet"]?["thumbnails"]?["high"]?["url"] ??
          json["snippet"]?["thumbnails"]?["medium"]?["url"] ??
          json["snippet"]?["thumbnails"]?["default"]?["url"] ??
          "",
      scheduledTime:
          json["liveStreamingDetails"]?["scheduledStartTime"] ?? "",
    );
  }
}