// lib/pages/admin_dashboard.dart

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String? selectedYear;
  String? selectedBranch;
  String? selectedExamType;
  File? selectedFile;

  final List<String> years = ['1st', '2nd', '3rd', '4th'];
  final List<String> branches = [
    'cse', 'ece', 'eee', 'mechanical', 'civil', 'chemical', 'biotech', 'metallurgy'
  ];
  final List<String> examTypes = ['minor1', 'mid', 'minor2', 'end'];

  int step = 1;

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> uploadFile(BuildContext context) async {
    if (selectedFile == null || selectedYear == null || selectedBranch == null || selectedExamType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please complete all selections and pick a file.')),
      );
      return;
    }

    try {
      String filePath = 'pyq_papers/$selectedYear/$selectedBranch/$selectedExamType.pdf';
      final ref = FirebaseStorage.instance.ref().child(filePath);
      await ref.putFile(selectedFile!);
      final url = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('pyq_papers').doc().set({
        'year': selectedYear,
        'branch': selectedBranch,
        'exam': selectedExamType,
        'url': url,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // ✅ Show success message before resetting
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload successful!')),
      );

      setState(() {
        step = 1;
        selectedFile = null;
        selectedYear = null;
        selectedBranch = null;
        selectedExamType = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (step == 1) {
      body = ListView(
        children: years.map((year) => ListTile(
          title: Text(year),
          onTap: () {
            setState(() {
              selectedYear = year;
              step = 2;
            });
          },
        )).toList(),
      );
    } else if (step == 2) {
      body = ListView(
        children: branches.map((branch) => ListTile(
          title: Text(branch),
          onTap: () {
            setState(() {
              selectedBranch = branch;
              step = 3;
            });
          },
        )).toList(),
      );
    } else if (step == 3) {
      body = ListView(
        children: examTypes.map((exam) => ListTile(
          title: Text(exam),
          onTap: () {
            setState(() {
              selectedExamType = exam;
              step = 4;
            });
          },
        )).toList(),
      );
    } else {
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            onPressed: pickFile,
            child: Text(selectedFile == null ? 'Pick PDF File' : 'File Selected'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () => uploadFile(context),
            child: const Text('Upload'),
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: body,
      ),
    );
  }
}

