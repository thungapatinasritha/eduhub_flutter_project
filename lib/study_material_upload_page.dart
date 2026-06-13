import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StudyMaterialUploadPage extends StatefulWidget {
  @override
  _StudyMaterialUploadPageState createState() =>
      _StudyMaterialUploadPageState();
}

class _StudyMaterialUploadPageState extends State<StudyMaterialUploadPage> {
  int step = 1;
  String? selectedYear;
  String? selectedSem;
  String? selectedBranch;
  String? selectedSubject;
  File? selectedFile;

  final List<String> years = ['1st', '2nd', '3rd', '4th'];
  final List<String> sems = ['1', '2'];
  final List<String> branches = [
    'cse', 'ece', 'eee', 'mechanical', 'civil', 'chemical', 'biotech', 'metallurgy'
  ];

  final Map<String, List<String>> subjectMap = {
    // Common First Year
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


  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null) {
      selectedFile = File(result.files.single.path!);
      setState(() {});
    }
  }


  Future<void> uploadFile() async {
    if (selectedYear == null || selectedSem == null || selectedBranch == null || selectedSubject == null || selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please complete all fields and select a file.")),
      );
      return;
    }

    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${selectedSubject}.pdf';
      final ref = FirebaseStorage.instance
          .ref()
          .child('study_materials/$selectedYear/$selectedSem/$selectedBranch/$fileName');

      await ref.putFile(selectedFile!);

      final downloadURL = await ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('study_materials').add({
        'year': selectedYear,
        'semester': selectedSem,
        'branch': selectedBranch,
        'subject': selectedSubject,
        'file_url': downloadURL,
        'uploaded_at': Timestamp.now(),
      });

      // ✅ Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Uploaded Successfully")),
        );
      }

      // Optional: clear the form
      setState(() {
        selectedYear = null;
        selectedSem = null;
        selectedBranch = null;
        selectedSubject = null;
        selectedFile = null;
      });

    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload failed: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    switch (step) {
      case 1:
        content = buildDropdownStep("Select Year", years, (val) {
          selectedYear = val;
          setState(() => step = 2);
        });
        break;
      case 2:
        content = buildDropdownStep("Select Semester", sems, (val) {
          selectedSem = val;
          setState(() => step = 3);
        });
        break;
      case 3:
        content = buildDropdownStep("Select Branch", branches, (val) {
          selectedBranch = val;
          setState(() => step = 4);
        });
        break;
      case 4:
        final key = '${selectedYear}-${selectedSem}-${selectedBranch}';
        final subjects = subjectMap[key] ?? [];
        content = buildDropdownStep("Select Subject", subjects, (val) {
          selectedSubject = val;
          setState(() => step = 5);
        });
        break;
      case 5:
        content = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: pickFile,
              child: Text(selectedFile == null ? "Pick File" : "File Selected"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: uploadFile,
              child: Text("Upload"),
            ),
          ],
        );
        break;
      default:
        content = SizedBox.shrink();
    }

    return Scaffold(
      appBar: AppBar(title: Text("Upload Study Materials")),
      body: Center(child: Padding(padding: EdgeInsets.all(20), child: content)),
    );
  }

  Widget buildDropdownStep(String title, List<String> options, Function(String?) onChanged) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(title, style: TextStyle(fontSize: 20)),
        SizedBox(height: 20),
        DropdownButton<String>(
          value: null,
          hint: Text("Select $title"),
          items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
        )
      ],
    );
  }
}
