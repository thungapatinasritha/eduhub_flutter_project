import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'pdf_view_page.dart'; // Add this at the top
import 'dart:io'; // Add this too

class UserDashboard extends StatefulWidget {
  const UserDashboard({Key? key}) : super(key: key);

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  String? selectedYear;
  String? selectedBranch;
  String? selectedExamType;

  final List<String> years = ['1st', '2nd', '3rd', '4th'];
  final List<String> branches = [
    'cse', 'ece', 'eee', 'mechanical', 'civil', 'metallurgy', 'biotech', 'chemical'
  ];
  final List<String> examTypes = ['minor1', 'mid', 'minor2', 'end'];

  @override
  Widget build(BuildContext context) {
    if (selectedYear == null) {
      return selectionScreen(
        title: 'Select Year',
        options: years,
        onSelected: (value) => setState(() => selectedYear = value),
      );
    }

    if (selectedBranch == null) {
      return selectionScreen(
        title: 'Select Branch',
        options: branches,
        onSelected: (value) => setState(() => selectedBranch = value),
      );
    }

    if (selectedExamType == null) {
      return selectionScreen(
        title: 'Select Exam Type',
        options: examTypes,
        onSelected: (value) => setState(() => selectedExamType = value),
      );
    }

    // Show files after all selections are made
    return Scaffold(
      appBar: AppBar(
        title: const Text("Available Files"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              selectedExamType = null;
            });
          },
        ),
      ),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('pyq_papers')
            .where('year', isEqualTo: selectedYear)
            .where('branch', isEqualTo: selectedBranch)
            .where('exam', isEqualTo: selectedExamType)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No files found for this selection."));
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final fileUrl = data['url'];
              final timestamp = data['timestamp'] as Timestamp?;
              final uploadTime = timestamp?.toDate().toString().split('.')[0] ?? 'No time';

              return ListTile(
                title: Text("Uploaded on: $uploadTime"),
                subtitle: Text("Tap download to open file"),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                  onPressed: () async {
                    await downloadFile(fileUrl);
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget selectionScreen({
    required String title,
    required List<String> options,
    required void Function(String) onSelected,
  }) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView.builder(
        itemCount: options.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(options[index].toUpperCase()),
            onTap: () => onSelected(options[index]),
          );
        },
      ),
    );
  }




  Future<void> downloadFile(String fileUrl) async {
    if (fileUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid file URL.")),
      );
      return;
    }

    Map<Permission, PermissionStatus> statuses = await [
      Permission.storage,
      Permission.manageExternalStorage,
    ].request();

    if (statuses[Permission.storage]!.isGranted || statuses[Permission.manageExternalStorage]!.isGranted) {
      try {
        var dir = await getExternalStorageDirectory();
        if (dir != null) {
          String savePath = '${dir.path}/${DateTime.now().millisecondsSinceEpoch}.pdf';

          Dio dio = Dio();
          await dio.download(fileUrl, savePath);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("File downloaded to $savePath")),
          );

          // 🎯 Instead of opening external app, open inside your Flutter app!
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => PDFViewPage(filePath: savePath)),
          );

        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to find storage directory.")),
          );
        }
      } catch (e) {
        print("Download error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Download failed. Try again.")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Storage permission denied.")),
      );
      openAppSettings();
    }
  }

}
