import 'package:flutter/material.dart';

import '../models/live_stream_model.dart';
import '../services/youtube_service.dart';
import '../widgets/live_info_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() =>
      _HomeScreenState();
}

class _HomeScreenState
    extends State<HomeScreen> {
  final TextEditingController controller =
      TextEditingController();

  final YoutubeService youtubeService =
      YoutubeService();

  bool isLoading = false;

  LiveStreamModel? liveStream;

  String message = "";

  Future<void> checkLive() async {
  if (controller.text.trim().isEmpty) {
    return;
  }

  setState(() {
    isLoading = true;
    message = "";
    liveStream = null;
  });

  try {

    String? channelId =
        await youtubeService.getChannelId(
      controller.text.trim(),
    );

    print("Found Channel ID: $channelId");

    if (channelId == null) {
      setState(() {
        message = "Channel not found";
        isLoading = false;
      });
      return;
    }

    final result =
        await youtubeService.getLiveDetails(
      channelId,
    );

    if (result == null) {
      message = "Channel is Offline";
    } else {
      liveStream = result;
    }

  } catch (e) {
    message = e.toString();
  }

  setState(() {
    isLoading = false;
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "YouTube Live Checker",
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

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: checkLive,
                child: const Text(
                  "Check Live Status",
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (isLoading)
              const CircularProgressIndicator(),

            if (message.isNotEmpty)
              Text(
                message,
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),

            if (liveStream != null)
              Expanded(
                child: SingleChildScrollView(
                  child: LiveInfoCard(
                    stream: liveStream!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}