import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb

// Screens
import 'screens/home_page.dart';
import 'screens/employee_login_page.dart';
import 'screens/admin_login_page.dart';
import 'screens/employee_dashboard.dart'; // Used via MaterialPageRoute
import 'screens/leave_request_page.dart';
import 'screens/permission_request_page.dart';
import 'screens/leave_status_page.dart';
import 'screens/admin_dashboard.dart';
import 'screens/employee_dashboard.dart';
import 'screens/attendance_page.dart';
import 'screens/employee_signup_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: "AIzaSyDi1uIWUwz14oXpTIBvgdnIDqCY_HIDuyw",
        authDomain: "attendanceappfinal-23f3c.firebaseapp.com",
        projectId: "attendanceappfinal-23f3c",
        storageBucket: "attendanceappfinal-23f3c.appspot.com",
        messagingSenderId: "652302334222",
        appId: "1:652302334222:web:f425d3143e5b24611bff5f",
        measurementId: "G-ECLBTS2PZL",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoAttendance Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF2F7FF),
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(fontSize: 16),
        ),
      ),
      initialRoute: '/home',
      routes: {
        '/home': (context) => HomePage(),
        '/employee_login': (context) => EmployeeLoginPage(),
        '/admin_login': (context) => AdminLoginPage(),
        '/admin_dashboard': (context) => AdminDashboard(),
        '/employee_dashboard': (context) => EmployeeDashboard(),
        '/leave_request': (context) => LeaveRequestPage(),
        '/employee_signup': (context) => EmployeeSignupPage(),

        // ⚠️ DO NOT register employee_dashboard here. It's used via MaterialPageRoute with data.
      },
    );
  }
}
