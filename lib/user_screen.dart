import 'package:flutter/material.dart';

class UserScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Welcome User')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Hi, User!", style: TextStyle(fontSize: 20)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/user_dashboard');
              },
              child: Text("Previous Year Papers"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/study_materials_view');
              },
              child: Text("Study Materials"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/college_updates');
              },
              child: Text("College Updates"),
            ),
          ],
        ),
      ),
    );
  }
}
