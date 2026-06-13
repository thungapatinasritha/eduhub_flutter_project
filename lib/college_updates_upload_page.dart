import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class CollegeUpdatesUploadPage extends StatefulWidget {
  @override
  _CollegeUpdatesUploadPageState createState() => _CollegeUpdatesUploadPageState();
}

class _CollegeUpdatesUploadPageState extends State<CollegeUpdatesUploadPage> {
  File? _selectedFile;
  bool _isLoading = false;

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _uploadFile() async {
    if (_selectedFile == null) return;

    setState(() => _isLoading = true);

    try {
      final fileName = DateTime.now().millisecondsSinceEpoch.toString();
      final storageRef = FirebaseStorage.instance.ref().child('college_updates/$fileName.jpg');
      await storageRef.putFile(_selectedFile!);
      final fileUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance.collection('college_updates').add({
        'imageUrl': fileUrl,
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _selectedFile = null;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Event poster uploaded!")));
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: ${e.toString()}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Upload College Event Poster")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _selectedFile != null
                ? Image.file(_selectedFile!, height: 200)
                : Container(
              height: 200,
              color: Colors.grey[300],
              child: Center(child: Text("No file selected")),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: Icon(Icons.folder),
              label: Text("Pick File from Downloads"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadFile,
              child: _isLoading ? CircularProgressIndicator() : Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }
}
