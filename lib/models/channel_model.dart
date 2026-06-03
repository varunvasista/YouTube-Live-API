class ChannelModel {
  final String title;
  final String thumbnail;
  final String subscriberCount;

  ChannelModel({
    required this.title,
    required this.thumbnail,
    required this.subscriberCount,
  });

  factory ChannelModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return ChannelModel(
      title: json["snippet"]["title"] ?? "",
      thumbnail:
          json["snippet"]["thumbnails"]["high"]["url"] ?? "",
      subscriberCount:
          json["statistics"]["subscriberCount"] ?? "0",
    );
  }
}