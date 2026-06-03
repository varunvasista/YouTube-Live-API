import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/live_stream_model.dart';
import '../models/upcoming_stream_model.dart';
import '../services/youtube_service.dart';
import '../widgets/live_info_card.dart';
import '../models/channel_model.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {
      String formatSubscribers(
  String count,
) {
  final value =
      int.tryParse(count) ?? 0;

  if (value >= 1000000) {
    return "${(value / 1000000).toStringAsFixed(1)}M";
  }

  if (value >= 1000) {
    return "${(value / 1000).toStringAsFixed(1)}K";
  }

  return value.toString();
}
  final TextEditingController controller =
      TextEditingController();

  final YoutubeService youtubeService =
      YoutubeService();

  bool isLoading = false;

  String message = "";
ChannelModel? channel;
  LiveStreamModel? liveStream;

  List<UpcomingStreamModel>
      upcomingStreams = [];
  
  Future<void> checkChannel() async {
    
    if (controller.text.trim().isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
      channel = null;
      message = "";
      liveStream = null;
      upcomingStreams = [];
    });

    try {
      String? channelId =
          await youtubeService.getChannelId(
        controller.text.trim(),
      );
      final channelData =
    await youtubeService.getChannelDetails(
  channelId!,
);

      print(
          "Found Channel ID: $channelId");

      if (channelId == null) {
        setState(() {
          message = "Channel not found";
        });
        return;
      }

      final live =
          await youtubeService
              .getLiveDetails(
        channelId,
      );

      final upcoming =
          await youtubeService
              .getUpcomingStreams(
        channelId,
      );
      final filteredUpcoming =
    upcoming.where((stream) {
  final scheduledTime =
      DateTime.parse(
        stream.scheduledTime,
      );

  return scheduledTime.isAfter(
    DateTime.now(),
  );
}).toList();
    print("Upcoming Count: ${upcoming.length}");
      setState(() {
  channel = channelData;
  liveStream = live;
  upcomingStreams = filteredUpcoming;
  message = "";
});
    } catch (e) {
      setState(() {
        message = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildUpcomingCard(
    UpcomingStreamModel stream) {

  final formattedDate = DateFormat(
  'dd MMM yyyy, hh:mm a',
).format(
  DateTime.parse(
    stream.scheduledTime,
  ).toLocal(),
);
   
  return Card(
    elevation: 3,
    margin:
        const EdgeInsets.symmetric(
      vertical: 8,
    ),
    child: Padding(
      padding:
          const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
            
        children: [
          ClipRRect(
            borderRadius:
                BorderRadius.circular(8),
                
            child: 
           
            Image.network(
  stream.thumbnail,
  width: 120,
  height: 70,
  fit: BoxFit.cover,
  errorBuilder: (
    context,
    error,
    stackTrace,
  ) {
    return Container(
      width: 120,
      height: 70,
      color: Colors.grey.shade300,
      child: const Icon(
        Icons.live_tv,
        size: 40,
      ),
    );
  },
),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  stream.title,
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  "Scheduled: $formattedDate",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "YouTube Live & Upcoming Streams",
        ),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration:
                  const InputDecoration(
                labelText:
                    "Enter Channel Name",
                border:
                    OutlineInputBorder(),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    checkChannel,
                child: const Text(
                  "Check Streams",
                ),
              ),
            ),

            const SizedBox(
              height: 16,
            ),

            if (isLoading)
              const Center(
                child:
                    CircularProgressIndicator(),
              ),

            

            Expanded(
              child:
                  SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,
                  children: [
                    if (channel != null)
  Card(
    elevation: 4,
    margin: const EdgeInsets.only(
      bottom: 20,
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundImage:
                NetworkImage(
              channel!.thumbnail,
            ),
          ),

          const SizedBox(width: 16),

          Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                channel!.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 6,
              ),

              Text(
                "${formatSubscribers(channel!.subscriberCount)} Subscribers",
              ),

              Text(
                "${liveStream != null ? 1 : 0} Live Stream",
              ),

              Text(
                "${upcomingStreams.length} Upcoming Streams",
              ),
            ],
          ),
        ],
      ),
    ),
  ),
                    const Text(
  "🔴 LIVE",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 10),

if (liveStream != null)
  LiveInfoCard(
    stream: liveStream!,
  )
else
  Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            Icons.live_tv,
            color: Colors.red,
          ),
          SizedBox(width: 10),
          Text(
            "Channel is not live currently",
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  ),

                    const Text(
  "📅 UPCOMING STREAMS",
  style: TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
  ),
),

const SizedBox(height: 10),

if (upcomingStreams.isNotEmpty)

  ...upcomingStreams.map(
    (stream) =>
        buildUpcomingCard(stream),
  )

else

  Card(
    child: Padding(
      padding:
          const EdgeInsets.all(16),
      child: Row(
        children: const [
          Icon(
            Icons.schedule,
            color: Colors.grey,
          ),

          SizedBox(width: 10),

          Text(
            "No scheduled videos",
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    ),
  ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}