import 'package:flutter/material.dart';

class AdminScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Welcome Admin')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Hi, Admin!", style: TextStyle(fontSize: 20)),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/pyq');
              },
              child: Text("Upload PYQ Papers"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/study_materials_upload');
              },
              child: Text("Upload Study Materials"),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/upload_college_update');
              },
              child: Text("Upload College Updates"),
            ),
          ],
        ),
      ),
    );
  }
}
