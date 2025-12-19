import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MatchDetailScreen extends StatefulWidget {
  final String matchId;
  const MatchDetailScreen({required this.matchId, super.key});

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  final matchRef = FirebaseFirestore.instance.collection('matches');
  late DocumentReference matchDoc;

  final TextEditingController batsmanCtrl = TextEditingController();
  final TextEditingController bowlerCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    matchDoc = matchRef.doc(widget.matchId);
  }

  // ================= HELPERS =================
  int _runsA(Map s) => s['teamA'] ?? 0;
  int _runsB(Map s) => s['teamB'] ?? 0;
  int _wkA(Map s) => s['wicketsA'] ?? 0;
  int _wkB(Map s) => s['wicketsB'] ?? 0;
  String _bat(Map s) => s['currentBatting'] ?? 'A';
  int _balls(Map s) => s['balls'] ?? 0;
  int _maxOvers(Map s) => s['maxOvers'] ?? 5;

  String oversText(int balls) => "${balls ~/ 6}.${balls % 6}";

  // ================= ADD RUNS =================
  Future<void> addRuns(int r) async {
    final snap = await matchDoc.get();
    final data = snap.data() as Map<String, dynamic>;
    final score = Map<String, dynamic>.from(data['score'] ?? {});

    // STOP if match ended
    if (data['winner'] != null) return;

    if (_bat(score) == 'A') {
      score['teamA'] = _runsA(score) + r;
    } else {
      score['teamB'] = _runsB(score) + r;

      // 🎯 TARGET CHASE LOGIC (IMPORTANT FIX)
      int target = _runsA(score) + 1;
      if (_runsB(score) >= target) {
        await matchDoc.update({
          'score': score,
          'winner': data['teamB'],
          'isLive': false,
        });
        return;
      }
    }

    score['balls'] = _balls(score) + 1;

    // Overs finished
    if (_balls(score) >= _maxOvers(score) * 6) {
      if (_bat(score) == 'A') {
        score['currentBatting'] = 'B';
        score['balls'] = 0;
      } else {
        String winner = decideWinner(score, data['teamA'], data['teamB']);
        await matchDoc.update({
          'score': score,
          'winner': winner,
          'isLive': false,
        });
        return;
      }
    }

    await matchDoc.update({'score': score});
  }

  // ================= ADD WICKET =================
  Future<void> addWicket() async {
    final snap = await matchDoc.get();
    final data = snap.data() as Map<String, dynamic>;
    final score = Map<String, dynamic>.from(data['score'] ?? {});

    if (data['winner'] != null) return;

    const int totalPlayers = 11;
    score['balls'] = _balls(score) + 1;

    if (_bat(score) == 'A') {
      int w = _wkA(score) + 1;
      score['wicketsA'] = w;
      if (w >= totalPlayers - 1) {
        score['currentBatting'] = 'B';
        score['balls'] = 0;
      }
    } else {
      int w = _wkB(score) + 1;
      score['wicketsB'] = w;
      if (w >= totalPlayers - 1) {
        String winner = decideWinner(score, data['teamA'], data['teamB']);
        await matchDoc.update({
          'score': score,
          'winner': winner,
          'isLive': false,
        });
        return;
      }
    }

    await matchDoc.update({'score': score});
  }

  // ================= WINNER =================
  String decideWinner(Map score, String teamA, String teamB) {
    int a = _runsA(score);
    int b = _runsB(score);
    if (a > b) return teamA;
    if (b > a) return teamB;
    return 'Match Draw';
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: matchDoc.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final score = Map<String, dynamic>.from(data['score'] ?? {});

        return Scaffold(
          appBar: AppBar(title: Text(data['title'] ?? 'Match')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${data['teamA']}  ${_runsA(score)}/${_wkA(score)}', style: const TextStyle(fontSize: 20)),
              Text('${data['teamB']}  ${_runsB(score)}/${_wkB(score)}', style: const TextStyle(fontSize: 20)),

              const SizedBox(height: 6),
              Text('Overs: ${oversText(_balls(score))} / ${_maxOvers(score)}'),

              const SizedBox(height: 6),
              Text('Batting: ${_bat(score) == 'A' ? data['teamA'] : data['teamB']}', style: const TextStyle(fontWeight: FontWeight.bold)),

              const Divider(height: 30),

              TextField(controller: batsmanCtrl, decoration: const InputDecoration(labelText: 'Batsman')),
              TextField(controller: bowlerCtrl, decoration: const InputDecoration(labelText: 'Bowler')),

              const SizedBox(height: 10),

              if (data['winner'] != null)
                Text('Winner: ${data['winner']}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),

              const SizedBox(height: 20),

              Row(children: [
                ElevatedButton(onPressed: () => addRuns(1), child: const Text('+1')),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: () => addRuns(4), child: const Text('+4')),
                const SizedBox(width: 10),
                ElevatedButton(onPressed: () => addRuns(6), child: const Text('+6')),
              ]),

              const SizedBox(height: 10),
              ElevatedButton(onPressed: addWicket, child: const Text('Wicket')),
            ]),
          ),
        );
      },
    );
  }
}
