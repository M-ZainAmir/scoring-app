import 'package:cloud_firestore/cloud_firestore.dart';

class MatchModel {
  String id;
  String title;
  String teamA;
  String teamB;
  String venue;
  Timestamp date;
  bool isLive;

  // Score Map → complete cricket structure
  String currentBatting;  // "A" or "B"
  int wicketsA;
  int wicketsB;
  int runsA;
  int runsB;
  int totalPlayers;
  int innings;            // 1 or 2

  MatchModel({
    required this.id,
    required this.title,
    required this.teamA,
    required this.teamB,
    required this.venue,
    required this.date,
    required this.isLive,
    required this.currentBatting,
    required this.wicketsA,
    required this.wicketsB,
    required this.runsA,
    required this.runsB,
    required this.totalPlayers,
    required this.innings,
  });

  factory MatchModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final score = Map<String, dynamic>.from(data['score'] ?? {});

    return MatchModel(
      id: doc.id,
      title: data['title'] ?? '',
      teamA: data['teamA'] ?? '',
      teamB: data['teamB'] ?? '',
      venue: data['venue'] ?? '',
      date: data['date'] ?? Timestamp.now(),
      isLive: data['isLive'] ?? false,

      // NEW IMPORTANT FIELDS
      currentBatting: score['currentBatting'] ?? "A",
      wicketsA: score['wicketsA'] ?? 0,
      wicketsB: score['wicketsB'] ?? 0,
      runsA: score['teamA'] ?? 0,
      runsB: score['teamB'] ?? 0,
      totalPlayers: score['totalPlayers'] ?? 11,
      innings: score['innings'] ?? 1,
    );
  }
}
