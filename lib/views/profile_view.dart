import 'package:flutter/material.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            SizedBox(height: 15),
            Text('User Profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('user@example.com', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}