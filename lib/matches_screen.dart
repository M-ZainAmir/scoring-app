import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'match_detail_screen.dart';
import 'match_model.dart';

class MatchesScreen extends StatelessWidget {
  final CollectionReference matchesRef = FirebaseFirestore.instance.collection('matches');

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: matchesRef.orderBy('date', descending: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Text('Error loading matches'));
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return Center(child: Text('No matches available'));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final match = MatchModel.fromDoc(docs[i]);
            return Card(
              child: ListTile(
                title: Text(match.title),
                subtitle: Text('${match.venue} — ${match.date.toDate().toLocal()}'),
                trailing: match.isLive ? Chip(label: Text('LIVE', style: TextStyle(color: Colors.white)), backgroundColor: Colors.red) : null,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailScreen(matchId: match.id))),
              ),
            );
          },
        );
      },
    );
  }
}
