import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddMatchScreen extends StatefulWidget {
  @override
  _AddMatchScreenState createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _form = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final teamACtrl = TextEditingController();
  final teamBCtrl = TextEditingController();
  final venueCtrl = TextEditingController();
  bool loading = false;

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => loading = true);
    final doc = FirebaseFirestore.instance.collection('matches').doc();
    await doc.set({
      'title': titleCtrl.text.trim(),
      'teamA': teamACtrl.text.trim(),
      'teamB': teamBCtrl.text.trim(),
      'venue': venueCtrl.text.trim(),
      'date': Timestamp.now(),
      'isLive': false,
      'score': {
        'teamA': 0,
        'teamB': 0,
        'wicketsA': 0,
        'wicketsB': 0,
        'overs': '0.0',
      },
    });
    setState(() => loading = false);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    teamACtrl.dispose();
    teamBCtrl.dispose();
    venueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Match')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(controller: titleCtrl, decoration: InputDecoration(labelText: 'Match Title'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: teamACtrl, decoration: InputDecoration(labelText: 'Team A'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: teamBCtrl, decoration: InputDecoration(labelText: 'Team B'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
              TextFormField(controller: venueCtrl, decoration: InputDecoration(labelText: 'Venue')),
              SizedBox(height: 12),
              ElevatedButton(onPressed: loading ? null : _save, child: loading ? CircularProgressIndicator() : Text('Save Match')),
            ],
          ),
        ),
      ),
    );
  }
}
