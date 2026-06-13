import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';
import 'pdf_view_page.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

Future<bool> requestStoragePermission() async {
  var status = await Permission.manageExternalStorage.status;

  if (!status.isGranted) {
    status = await Permission.manageExternalStorage.request();
  }

  return status.isGranted;
}



class StudyMaterialViewerPage extends StatefulWidget {
  @override
  _StudyMaterialViewerPageState createState() => _StudyMaterialViewerPageState();
}

class _StudyMaterialViewerPageState extends State<StudyMaterialViewerPage> {
  String? selectedYear;
  String? selectedSemester;
  String? selectedBranch;
  String? selectedSubject;

  List<String> years = ['1st', '2nd', '3rd', '4th'];
  List<String> semesters = ['1', '2'];
  List<String> branches = [
    'cse', 'ece', 'eee', 'mechanical',
    'civil', 'chemical', 'biotech', 'metallurgy'
  ];

  final Map<String, List<String>> subjectMap = {
    '1st-1': ['Maths-I', 'Physics', 'Chemistry', 'Basic Electrical Engineering'],
    '1st-2': ['Maths-II', 'English', 'Engineering Drawing', 'Environmental Studies'],

    // CSE
    '2nd-1-cse': ['Data Structures', 'Digital Logic Design', 'Mathematics-III', 'Discrete Maths' , 'OS'],
    '2nd-2-cse': ['OOPs using Java', 'DBMS', 'TOC', 'DAA' , 'COA'],
    '3rd-1-cse': ['Software Engineering', 'Computer Networks', 'Web Technologies', 'Compiler Design'],
    '3rd-2-cse': ['AI', 'Machine Learning', 'IoT', 'Cloud Computing'],
    '4th-1-cse': ['Big Data Analytics', 'Cyber Security', 'Blockchain Technology'],
    '4th-2-cse': ['Major Project', 'Seminar'],

    // ECE
    '2nd-1-ece': ['EDC', 'Signals & Systems', 'Maths-III', 'Switching Theory'],
    '2nd-2-ece': ['EMTL', 'Analog Circuits', 'LIC', 'Control Systems'],
    '3rd-1-ece': ['DSP', 'VLSI Design', 'MEFA', 'Microprocessors'],
    '3rd-2-ece': ['Embedded Systems', 'Communication Systems', 'Antennas'],
    '4th-1-ece': ['Wireless Communications', 'IoT for ECE'],
    '4th-2-ece': ['Project', 'Seminar'],

    // EEE
    '2nd-1-eee': ['Circuit Theory', 'Electromagnetics', 'DC Machines', 'Maths-III'],
    '2nd-2-eee': ['Transformers', 'Power Electronics', 'Control Systems', 'Analog Electronics'],
    '3rd-1-eee': ['AC Machines', 'Microcontrollers', 'Measurements'],
    '3rd-2-eee': ['Power Systems', 'High Voltage Engineering'],
    '4th-1-eee': ['Renewable Energy Systems', 'Switchgear & Protection'],
    '4th-2-eee': ['Project', 'Seminar'],

    // Mechanical
    '2nd-1-mechanical': ['Thermodynamics', 'Material Science', 'Fluid Mechanics', 'Maths-III'],
    '2nd-2-mechanical': ['Kinematics', 'Production Tech', 'Engineering Mechanics'],
    '3rd-1-mechanical': ['Heat Transfer', 'Dynamics of Machinery'],
    '3rd-2-mechanical': ['CAD/CAM', 'IC Engines'],
    '4th-1-mechanical': ['Robotics', 'Mechatronics'],
    '4th-2-mechanical': ['Project', 'Seminar'],

    // Civil
    '2nd-1-civil': ['Strength of Materials', 'Fluid Mechanics', 'Surveying'],
    '2nd-2-civil': ['Building Materials', 'Transportation Engineering'],
    '3rd-1-civil': ['Structural Analysis', 'Environmental Engineering'],
    '3rd-2-civil': ['Design of RC Structures', 'Construction Management'],
    '4th-1-civil': ['Prestressed Concrete', 'Irrigation Engineering'],
    '4th-2-civil': ['Project', 'Seminar'],

    // Chemical
    '2nd-1-chemical': ['Fluid Mechanics', 'Mechanical Operations', 'Maths-III'],
    '2nd-2-chemical': ['Heat Transfer', 'Mass Transfer-I'],
    '3rd-1-chemical': ['Chemical Reaction Engineering-I', 'Instrumentation'],
    '3rd-2-chemical': ['Mass Transfer-II', 'Process Control'],
    '4th-1-chemical': ['CRE-II', 'Plant Design'],
    '4th-2-chemical': ['Project', 'Seminar'],

    // Biotech
    '2nd-1-biotech': ['Cell Biology', 'Biochemistry', 'Maths-III'],
    '2nd-2-biotech': ['Microbiology', 'Genetics'],
    '3rd-1-biotech': ['Molecular Biology', 'Bioprocess Engineering'],
    '3rd-2-biotech': ['Genetic Engineering', 'Downstream Processing'],
    '4th-1-biotech': ['Bioinformatics', 'Immunology'],
    '4th-2-biotech': ['Project', 'Seminar'],

    // Metallurgy
    '2nd-1-metallurgy': ['Physical Metallurgy', 'Mineral Processing', 'Maths-III'],
    '2nd-2-metallurgy': ['Extractive Metallurgy', 'Phase Diagrams'],
    '3rd-1-metallurgy': ['Mechanical Metallurgy', 'Foundry Technology'],
    '3rd-2-metallurgy': ['Welding Technology', 'Corrosion'],
    '4th-1-metallurgy': ['Steel Making', 'Powder Metallurgy'],
    '4th-2-metallurgy': ['Project', 'Seminar'],
  };

  List<DocumentSnapshot> docs = [];

  @override
  Widget build(BuildContext context) {
    if (selectedYear == null) {
      return selectionScreen('Select Year', years, (val) => setState(() => selectedYear = val));
    }
    if (selectedSemester == null) {
      return selectionScreen('Select Semester', semesters, (val) => setState(() => selectedSemester = val));
    }
    if (selectedBranch == null) {
      return selectionScreen('Select Branch', branches, (val) => setState(() => selectedBranch = val));
    }

    String key = '$selectedYear-${selectedSemester!}-${selectedBranch!}';
    List<String>? subjects = subjectMap[key];
    if (selectedSubject == null && subjects != null) {
      return selectionScreen('Select Subject', subjects, (val) => setState(() => selectedSubject = val));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Study Materials")),
      body: FutureBuilder(
        future: FirebaseFirestore.instance
            .collection('study_materials')
            .where('year', isEqualTo: selectedYear)
            .where('semester', isEqualTo: selectedSemester)
            .where('branch', isEqualTo: selectedBranch)
            .where('subject', isEqualTo: selectedSubject)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No files found."));
          docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final fileUrl = doc['file_url'];
              return ListTile(
                title: Text(doc['subject']),
                trailing: IconButton(
                  icon: const Icon(Icons.download),
                    onPressed: () async {
                      bool granted = await requestStoragePermission();
                      if (!granted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Storage permission is required to download files.')),
                        );
                        return;
                      }
                      String fileName = fileUrl.split('/').last.split('?').first;

                      // Now proceed to download
                      await downloadFile(fileUrl, fileName); // Replace this with your actual download logic
                    }

                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget selectionScreen(String title, List<String> options, Function(String) onSelect) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        children: options.map((item) => ListTile(
          title: Text(item),
          onTap: () {
            onSelect(item); // No permission check here
          },
        )).toList(),
      ),
    );
  }


  Future<void> downloadFile(String fileUrl,String fileName) async {
    if (fileUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid file URL.")),
      );
      return;
    }

    final status = await Permission.storage.request();
    if (status.isGranted) {
      try {
        final dir = await getExternalStorageDirectory();
        final filePath = '${dir!.path}/${DateTime.now().millisecondsSinceEpoch}.pdf';

        await Dio().download(fileUrl, filePath);

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Downloaded to $filePath')));

        Navigator.push(context, MaterialPageRoute(builder: (_) => PDFViewPage(filePath: filePath)));
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Permission denied.")));
      openAppSettings();
    }
  }
}

class PDFViewPage extends StatelessWidget {
  final String filePath;

  const PDFViewPage({required this.filePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("View PDF")),
      body: PDFViewPage(filePath: filePath),
    );
  }
}
