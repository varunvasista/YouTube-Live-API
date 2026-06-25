import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/upcoming_stream_model.dart';
import '../models/live_stream_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Saves/updates multiple upcoming streams in Firestore using batch operations
  Future<void> saveUpcomingStreams(List<UpcomingStreamModel> streams) async {
    print("FIRESTORE_SERVICE: saveUpcomingStreams called with ${streams.length} streams.");
    if (streams.isEmpty) {
      print("FIRESTORE_SERVICE: Stream list is empty. Exiting.");
      return;
    }

    try {
      final videoIds = streams.map((s) => s.videoId).toList();
      print("FIRESTORE_SERVICE: Document IDs to write/update: $videoIds");

      // Query to check which streams already exist to preserve their 'createdAt' timestamp
      final existingVideoIds = <String>{};
      for (var i = 0; i < videoIds.length; i += 30) {
        final chunk = videoIds.sublist(i, min(i + 30, videoIds.length));
        print("FIRESTORE_SERVICE: Querying existing documents for chunk: $chunk");
        final snapshot = await _firestore
            .collection('scheduled_streams')
            .where(FieldPath.documentId, whereIn: List<dynamic>.from(chunk))
            .get();
        
        for (final doc in snapshot.docs) {
          existingVideoIds.add(doc.id);
        }
      }
      print("FIRESTORE_SERVICE: Found existing document IDs in Firestore: $existingVideoIds");

      print("FIRESTORE_SERVICE: Instantiating write batch...");
      final batch = _firestore.batch();

      for (final stream in streams) {
        final docRef = _firestore.collection('scheduled_streams').doc(stream.videoId);
        final isExisting = existingVideoIds.contains(stream.videoId);

        final data = {
          "videoId": stream.videoId,
          "title": stream.title,
          "description": stream.description,
          "thumbnail": stream.thumbnail,
          "scheduledTime": stream.scheduledTime,
          "channelId": stream.channelId,
          "channelName": stream.channelName,
          "status": stream.liveBroadcastContent == "none"? "ended": stream.liveBroadcastContent, 
          "updatedAt": FieldValue.serverTimestamp(),
        };

        if (!isExisting) {
          data["createdAt"] = FieldValue.serverTimestamp();
        }

        print("FIRESTORE_SERVICE: Adding set operation to batch for doc ID: ${stream.videoId} (isExisting: $isExisting)");
        batch.set(docRef, data, SetOptions(merge: true));
      }

      print("FIRESTORE_SERVICE: Awaiting batch commit...");
      await batch.commit();
      print("Successfully synced ${streams.length} upcoming streams to Firestore");
    } catch (e, stackTrace) {
      print("FIRESTORE_SERVICE ERROR: Error saving upcoming streams to Firestore: $e");
      if (e is FirebaseException) {
        print("FirebaseException Code: ${e.code}");
        print("FirebaseException Message: ${e.message}");
      }
      print("FIRESTORE_SERVICE ERROR: Stack trace:\n$stackTrace");
      rethrow;
    }
  }

  /// Fetches upcoming streams from Firestore
  Future<List<UpcomingStreamModel>> getUpcomingStreams() async {
    print("FIRESTORE_SERVICE: getUpcomingStreams called.");
    try {
      final snapshot = await _firestore
          .collection('scheduled_streams')
          .where('status', isEqualTo: 'upcoming')
          .get();

      print("FIRESTORE_SERVICE: Successfully fetched ${snapshot.docs.length} upcoming streams from Firestore.");
      return snapshot.docs
          .map((doc) => UpcomingStreamModel.fromFirestore(doc.data()))
          .toList();
    } catch (e, stackTrace) {
      print("FIRESTORE_SERVICE ERROR: Error fetching upcoming streams from Firestore: $e");
      if (e is FirebaseException) {
        print("FirebaseException Code: ${e.code}");
        print("FirebaseException Message: ${e.message}");
      }
      print("FIRESTORE_SERVICE ERROR: Stack trace:\n$stackTrace");
      rethrow;
    }
  }

  /// Deletes streams whose scheduled time has already passed
  Future<void> deletePassedStreams() async {
    print("FIRESTORE_SERVICE: deletePassedStreams called.");
    try {
      final nowIso = DateTime.now().toUtc().toIso8601String();
      print("FIRESTORE_SERVICE: Checking streams older than: $nowIso");
      final snapshot = await _firestore
          .collection('scheduled_streams')
          .where('scheduledTime', isLessThan: nowIso)
          .get();

      print("FIRESTORE_SERVICE: Found ${snapshot.docs.length} passed streams to delete.");
      if (snapshot.docs.isEmpty) {
        print("FIRESTORE_SERVICE: No passed streams to delete. Exiting.");
        return;
      }

      print("FIRESTORE_SERVICE: Instantiating write batch for deletes...");
      final batch = _firestore.batch();
      for (final doc in snapshot.docs) {
        print("FIRESTORE_SERVICE: Adding delete operation for doc ID: ${doc.id}");
        batch.delete(doc.reference);
      }

      print("FIRESTORE_SERVICE: Awaiting batch commit for deletes...");
      await batch.commit();
      print("Successfully deleted ${snapshot.docs.length} passed streams from Firestore");
    } catch (e, stackTrace) {
      print("FIRESTORE_SERVICE ERROR: Error deleting passed streams from Firestore: $e");
      if (e is FirebaseException) {
        print("FirebaseException Code: ${e.code}");
        print("FirebaseException Message: ${e.message}");
      }
      print("FIRESTORE_SERVICE ERROR: Stack trace:\n$stackTrace");
      rethrow;
    }
  }

  /// Updates stream status (e.g. from 'upcoming' to 'live' or 'completed')
  Future<void> updateStreamStatus(String videoId, String status) async {
    print("FIRESTORE_SERVICE: updateStreamStatus called for doc ID: $videoId with status: $status.");
    try {
      await _firestore
          .collection('scheduled_streams')
          .doc(videoId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print("Successfully updated status of stream $videoId to $status");
    } catch (e, stackTrace) {
      print("FIRESTORE_SERVICE ERROR: Error updating stream status in Firestore: $e");
      if (e is FirebaseException) {
        print("FirebaseException Code: ${e.code}");
        print("FirebaseException Message: ${e.message}");
      }
      print("FIRESTORE_SERVICE ERROR: Stack trace:\n$stackTrace");
      rethrow;
    }
  }

  /// Saves/updates multiple live streams in Firestore using batch operations
  Future<void> saveLiveStreams(List<LiveStreamModel> streams) async {
    print("[Live Sync] Found ${streams.length} live streams");
    if (streams.isEmpty) return;

    try {
      final videoIds = streams.map((s) => s.videoId).toList();

      // Query to check which streams already exist to preserve their 'createdAt' timestamp
      final existingVideoIds = <String>{};
      for (var i = 0; i < videoIds.length; i += 30) {
        final chunk = videoIds.sublist(i, min(i + 30, videoIds.length));
        final snapshot = await _firestore
            .collection('live_streams')
            .where(FieldPath.documentId, whereIn: List<dynamic>.from(chunk))
            .get();
        
        for (final doc in snapshot.docs) {
          existingVideoIds.add(doc.id);
        }
      }

      final batch = _firestore.batch();

      for (final stream in streams) {
        print('[LIVE] Writing document ${stream.videoId}');
        final docRef = _firestore.collection('live_streams').doc(stream.videoId);
        final isExisting = existingVideoIds.contains(stream.videoId);

        final data = {
          "videoId": stream.videoId,
          "title": stream.title,
          "description": stream.description,
          "thumbnail": stream.thumbnail,
          "channelId": stream.channelId,
          "channelName": stream.channelName,
          "status": "live",
          "liveStartTime": stream.liveStartTime,
          "viewerCount": int.tryParse(stream.viewerCount) ?? 0,
          "youtubeUrl": stream.youtubeUrl,
          "updatedAt": FieldValue.serverTimestamp(),
        };

        if (!isExisting) {
          data["createdAt"] = FieldValue.serverTimestamp();
        }

        batch.set(docRef, data, SetOptions(merge: true));
      }

      print('[LIVE] Starting batch commit');
      await batch.commit();
      print('[LIVE] Batch commit success');

      for (final stream in streams) {
        print('[LIVE] Document saved successfully (videoId: ${stream.videoId})');
      }
      print("[Live Sync] Successfully synced ${streams.length} live streams");
    } catch (e, stackTrace) {
      print('[LIVE ERROR] $e');
      print(stackTrace);
      rethrow;
    }
  }

  /// Fetches live streams from Firestore for a given channel (or all active if channelId is null)
  Future<List<LiveStreamModel>> getLiveStreamsFromFirestore({String? channelId}) async {
    try {
      Query query = _firestore
          .collection('live_streams')
          .where('status', isEqualTo: 'live');
      
      if (channelId != null) {
        query = query.where('channelId', isEqualTo: channelId);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => LiveStreamModel.fromFirestore(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e, stackTrace) {
      print("Error fetching live streams from Firestore: $e");
      print(stackTrace);
      rethrow;
    }
  }

  /// Deletes or marks as ended live streams for a channel that are no longer active
  Future<void> deleteEndedLiveStreams(String channelId, List<String> activeVideoIds) async {
    try {
      // Query all live streams for this channel in Firestore
      final snapshot = await _firestore
          .collection('live_streams')
          .where('channelId', isEqualTo: channelId)
          .where('status', isEqualTo: 'live')
          .get();

      final batch = _firestore.batch();
      var count = 0;

      for (final doc in snapshot.docs) {
        final videoId = doc.id;
        if (!activeVideoIds.contains(videoId)) {
          print("[Live Sync] Stream ended: $videoId");
          // Remove from collection
          batch.delete(doc.reference);
          count++;
        }
      }

      if (count > 0) {
        await batch.commit();
        print("[Live Sync] Successfully removed $count ended streams for channel $channelId");
      }
    } catch (e, stackTrace) {
      print("Error deleting ended streams from Firestore: $e");
      print(stackTrace);
      rethrow;
    }
  }

  /// Updates status of a live stream (e.g. to "ended" or "completed")
  Future<void> updateLiveStreamStatus(String videoId, String status) async {
    try {
      await _firestore
          .collection('live_streams')
          .doc(videoId)
          .update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print("Successfully updated status of live stream $videoId to $status");
    } catch (e, stackTrace) {
      print("Error updating live stream status in Firestore: $e");
      print(stackTrace);
      rethrow;
    }
  }

  /// Returns a real-time Stream of live streams from Firestore
  Stream<List<LiveStreamModel>> getLiveStreamsStream({String? channelId}) {
    Query query = _firestore
        .collection('live_streams')
        .where('status', isEqualTo: 'live');
    
    if (channelId != null) {
      query = query.where('channelId', isEqualTo: channelId);
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => LiveStreamModel.fromFirestore(doc.data() as Map<String, dynamic>))
        .toList());
  }

  /// Maps raw YouTube API video details to Firestore status details (status, scheduledStartTime, actualStartTime, actualEndTime).
  static Map<String, String> mapYouTubeDetailsToStatusInfo(Map<String, dynamic>? details) {
    String status = "ended";
    String scheduledStartTime = "";
    String actualStartTime = "";
    String actualEndTime = "";

    if (details != null) {
      final snippet = details["snippet"] ?? {};
      final liveDetails = details["liveStreamingDetails"] ?? {};
      final String liveBroadcastContent = snippet["liveBroadcastContent"] ?? "none";

      if (liveBroadcastContent == "upcoming") {
        status = "upcoming";
      } else if (liveBroadcastContent == "live") {
        status = "live";
      } else {
        status = "ended";
      }

      scheduledStartTime = liveDetails["scheduledStartTime"] ?? "";
      actualStartTime = liveDetails["actualStartTime"] ?? "";
      actualEndTime = liveDetails["actualEndTime"] ?? "";
    }

    return {
      "status": status,
      "scheduledStartTime": scheduledStartTime,
      "actualStartTime": actualStartTime,
      "actualEndTime": actualEndTime,
    };
  }

  /// Read all documents in scheduled_streams whose status is 'scheduled', 'live', or 'upcoming',
  /// query their status via the YouTube Videos API, and update Firestore documents in a batch.
  Future<void> checkScheduledStreamsStatus(dynamic youtubeService) async {
    try {
      print("FIRESTORE_SERVICE: checkScheduledStreamsStatus called.");
      
      // 1. Read all documents from scheduled_streams that are not ended
      final snapshot = await _firestore
    .collection('scheduled_streams')
    .where('status', whereIn: ['live', 'upcoming'])
    .get();

    final docs = snapshot.docs;

    print("FIRESTORE_SERVICE: Found ${docs.length} streams to check status for.");
     if (docs.isEmpty) return;

      final videoIds = docs.map((doc) => doc.id).toList();

      // 2. Fetch video details from YouTube in chunks of 50
      final detailsMap = <String, Map<String, dynamic>>{};
      for (var i = 0; i < videoIds.length; i += 50) {
        final chunk = videoIds.sublist(i, min(i + 50, videoIds.length));
        final detailsList = await youtubeService.fetchVideoDetailsList(chunk);
        for (final item in detailsList) {
          final id = item["id"]?.toString();
          if (id != null) {
            detailsMap[id] = item;
          }
        }
      }

      // 3. Batch update Firestore documents
      final batch = _firestore.batch();

      for (final doc in docs) {
        final videoId = doc.id;
        final details = detailsMap[videoId];

        final statusInfo = mapYouTubeDetailsToStatusInfo(details);
        final status = statusInfo["status"]!;
        final scheduledStartTime = statusInfo["scheduledStartTime"]!;
        final actualStartTime = statusInfo["actualStartTime"]!;
        final actualEndTime = statusInfo["actualEndTime"]!;

        if (details != null) {
          final snippet = details["snippet"] ?? {};
          final String liveBroadcastContent = snippet["liveBroadcastContent"] ?? "none";

          print('[STATUS CHECK] Checking video: $videoId');
          print('[STATUS CHECK] liveBroadcastContent: $liveBroadcastContent');
          print('[STATUS CHECK] Updating Firestore status: $status');
        } else {
          // If not found in the details API, it was likely deleted or private. We mark it as ended.
          print('[STATUS CHECK] Checking video: $videoId');
          print('[STATUS CHECK] liveBroadcastContent: none');
          print('[STATUS CHECK] Updating Firestore status: $status');
        }

        final updateData = {
          "status": status,
          "scheduledStartTime": scheduledStartTime,
          "lastCheckedAt": FieldValue.serverTimestamp(),
          "updatedAt": FieldValue.serverTimestamp(),
        };

        if (actualStartTime.isNotEmpty) {
          updateData["actualStartTime"] = actualStartTime;
        }
        if (actualEndTime.isNotEmpty) {
          updateData["actualEndTime"] = actualEndTime;
        }

        batch.update(doc.reference, updateData);
      }

      print('FIRESTORE_SERVICE: Starting status batch commit...');
      await batch.commit();
      print('FIRESTORE_SERVICE: Status batch commit success.');
    } catch (e, stackTrace) {
      print("FIRESTORE_SERVICE ERROR: Error in checkScheduledStreamsStatus: $e");
      print(stackTrace);
      rethrow;
    }
  }
}
