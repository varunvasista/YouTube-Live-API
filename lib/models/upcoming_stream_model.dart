class UpcomingStreamModel {
  final String title;
  final String videoId;
  final String thumbnail;
  final String scheduledTime;
  final String description;
  final String channelId;
  final String channelName;
  final String liveBroadcastContent;

  UpcomingStreamModel({
  required this.title,
  required this.videoId,
  required this.thumbnail,
  required this.scheduledTime,
  required this.description,
  required this.channelId,
  required this.channelName,
  required this.liveBroadcastContent,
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
      description: json["snippet"]?["description"] ?? "",
      channelId: json["snippet"]?["channelId"] ?? "",
      channelName: json["snippet"]?["channelTitle"] ?? "",
      liveBroadcastContent:
    json["snippet"]?["liveBroadcastContent"] ?? "none",
    );
  }

  factory UpcomingStreamModel.fromFirestore(
    Map<String, dynamic> map,
  ) {
    return UpcomingStreamModel(
      title: map["title"] ?? "",
      videoId: map["videoId"] ?? "",
      thumbnail: map["thumbnail"] ?? "",
      scheduledTime: map["scheduledTime"] ?? "",
      description: map["description"] ?? "",
      channelId: map["channelId"] ?? "",
      channelName: map["channelName"] ?? "",
      liveBroadcastContent: map["status"] ?? "none",
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      "videoId": videoId,
      "title": title,
      "description": description,
      "thumbnail": thumbnail,
      "scheduledTime": scheduledTime,
      "channelId": channelId,
      "channelName": channelName,
      "status": liveBroadcastContent == "none"? "ended": liveBroadcastContent,
    };
  }
}