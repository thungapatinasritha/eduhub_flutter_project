import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'login_page.dart';
import 'registration_page.dart';
import 'admin_screen.dart';
import 'user_dashboard.dart';
import 'user_screen.dart';
import 'admin_dashboard.dart';
import 'study_material_upload_page.dart';
import 'study_material_viewer_page.dart';
import 'college_updates_upload_page.dart';
import 'college_updates_view_page.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter App',
        initialRoute: '/',
        routes: {
          '/': (context) => HomeScreen(), // This is your Login/Register page
          '/login': (context) => LoginPage(),
          '/register': (context) => RegistrationPage(),
          '/user_screen': (context) => UserScreen(),
          '/admin_screen': (context) => AdminScreen(),
          '/pyq': (context) => AdminDashboard(),
          '/user_dashboard': (context) => UserDashboard(),
          '/study_materials_upload': (context) => StudyMaterialUploadPage(),
          '/study_materials_view': (context) => StudyMaterialViewerPage(),
          '/upload_college_update': (context) => CollegeUpdatesUploadPage(),
          '/college_updates': (context) => CollegeUpdatesViewPage(),
        }

    );
  }
}
