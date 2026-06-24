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
      List<LiveStreamModel> liveStreams = [];

List<UpcomingStreamModel>
    upcomingStreams = [];

  String firestoreSyncStatus = "Not Started";
  String lastSyncTime = "N/A";
   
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
  bool hasSearched = false;
  bool isLoading = false;

String message = "";

  ChannelModel? channel;
  Map<String, List<UpcomingStreamModel>>
groupStreamsByDate() {
  final Map<String, List<UpcomingStreamModel>>
      grouped = {};

  for (final stream in upcomingStreams) {
    final dateTime =
        DateTime.parse(stream.scheduledTime);

    final date =
        "${dateTime.day.toString().padLeft(2, '0')} "
        "${_monthName(dateTime.month)} "
        "${dateTime.year}";

    grouped.putIfAbsent(date, () => []);
    grouped[date]!.add(stream);
  }

  return grouped;
}

String _monthName(int month) {
  const months = [
    '',
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return months[month];
}
  
  Future<void> checkChannel() async {
    setState(() {
      hasSearched = true;
    });

    if (controller.text.trim().isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
      channel = null;
      message = "";
      liveStreams = [];
      upcomingStreams = [];
      firestoreSyncStatus = "Syncing...";
    });

    try {
      final channelId = await youtubeService.getChannelId(
        controller.text.trim(),
      );

      if (channelId == null) {
        setState(() {
          message = "Channel not found";
          firestoreSyncStatus = "Skipped (Channel not found)";
        });
        return;
      }
      print("STEP A");
      final channelData = await youtubeService.getChannelDetails(channelId);
      print("STEP B");
      final live = await youtubeService.getLiveStreams(
        channelId,
        channelName: controller.text.trim(),
      );
      print("STEP C");
      print("LIVE COUNT => ${live.length}");
      final upcoming = await youtubeService.getUpcomingStreams(channelId);

      print("STEP D");
      print("UPCOMING COUNT => ${upcoming.length}");

      final filteredUpcoming = upcoming.where((stream) {
        if (stream.scheduledTime.isEmpty) {
          return false;
        }

        final scheduledTime = DateTime.parse(stream.scheduledTime);
        return scheduledTime.isAfter(DateTime.now());
      }).toList();

      // Automatically trigger scheduled streams status check
      try {
        await youtubeService.checkScheduledStreamsStatus();
      } catch (e) {
        print("Failed to check scheduled streams status: $e");
      }

      setState(() {
        channel = channelData;
        liveStreams = live;
        upcomingStreams = filteredUpcoming;
        if (live.isEmpty) {
          firestoreSyncStatus = "No active streams found (Skipped)";
        } else {
          firestoreSyncStatus = "Successfully Synced";
        }
        lastSyncTime = DateFormat('hh:mm:ss a').format(DateTime.now());
        message = "";
      });
    } catch (e) {
      setState(() {
        message = e.toString();
        firestoreSyncStatus = "Failed: $e";
        lastSyncTime = DateFormat('hh:mm:ss a').format(DateTime.now());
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
                "${liveStreams.length} Live Streams",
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
  Card(
    elevation: 4,
    margin: const EdgeInsets.only(bottom: 20),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.dashboard, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                "Firestore Sync Diagnostics",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Text("Live Stream Count: ${liveStreams.length}", style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 6),
          Text("Live Video IDs: ${liveStreams.isEmpty ? 'None' : liveStreams.map((s) => s.videoId).join(', ')}", style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 6),
          Text("Firestore Sync Status: $firestoreSyncStatus", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text("Last Sync Time: $lastSyncTime", style: const TextStyle(fontSize: 15)),
        ],
      ),
    ),
  ),
                    if (hasSearched) ...[
  const Text(
    "🔴 LIVE",
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 10),

  if (liveStreams.isNotEmpty)
  Column(
  children: liveStreams
      .map(
        (stream) => Padding(
          padding: const EdgeInsets.only(
            bottom: 12,
          ),
          child: LiveInfoCard(
            stream: stream,
          ),
        ),
      )
      .toList(),
)
else
  const Card(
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
            "No active live streams found",
          ),
        ],
      ),
    ),
  ),
  const SizedBox(height: 20),

  const Text(
    " UPCOMING STREAMS",
    style: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
    ),
  ),

  const SizedBox(height: 10),

  if (upcomingStreams.isNotEmpty)
  ...groupStreamsByDate()
      .entries
      .map(
        (entry) => Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 12,
              ),
              child: Text(
                " ${entry.key}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),
            ),

            ...entry.value.map(
              (stream) =>
                  buildUpcomingCard(stream),
            ),
          ],
        ),
      )
  else
    Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
  Icons.schedule,
  color: Colors.orange,
  size: 30,
),
            SizedBox(width: 10),
            Text("No scheduled videos"),
          ],
        ),
      ),
    ),
]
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