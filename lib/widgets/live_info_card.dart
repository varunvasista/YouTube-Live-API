import 'package:flutter/material.dart';

import '../models/live_stream_model.dart';
import '../screens/video_player_screen.dart';
class LiveInfoCard extends StatelessWidget {
  final LiveStreamModel stream;

  const LiveInfoCard({
    super.key,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoId: stream.videoId,
        ),
      ),
    );
  },
  child: Card(
      elevation: 5,
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "🔴 LIVE",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),

            const SizedBox(height: 15),

 GestureDetector(
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(
          videoId: stream.videoId,
        ),
      ),
    );
  },
  child: Image.network(
    stream.thumbnail,
    height: 180,
    fit: BoxFit.cover,
    errorBuilder: (
      context,
      error,
      stackTrace,
    ) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        child: const Icon(
          Icons.live_tv,
          size: 80,
        ),
      );
    },
  ),
),
            const SizedBox(height: 15),

            Text(
              stream.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 10),

            Text(
              "Video ID: ${stream.videoId}",
            ),

            const SizedBox(height: 8),

            Text(
              "Viewers: ${stream.viewerCount}",
            ),
          ],
        ),
      ),
  )
  );
  }
}