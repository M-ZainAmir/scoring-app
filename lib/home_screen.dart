import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'matches_screen.dart';
import 'add_match_screen.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final userEmail = auth.currentUser?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('Cricket Pro'),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            tooltip: 'Add Match (Admin)',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddMatchScreen())),
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await auth.signOut();
            },
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: Icon(Icons.person),
                title: Text('Logged in as'),
                subtitle: Text(userEmail),
              ),
            ),
            SizedBox(height: 12),
            Expanded(child: MatchesScreen()),
          ],
        ),
      ),
    );
  }
}
