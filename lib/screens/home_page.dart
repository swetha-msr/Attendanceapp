import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("GeoAttendance Home")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Welcome to GeoAttendance Pro",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              _buildHomeButton(
                context,
                label: "👤 Employee Login",
                color: Colors.green,
                routeName: '/employee_login',
              ),
              _buildHomeButton(
                context,
                label: "📝 Employee Signup", // <-- New Button
                color: Colors.orange,
                routeName: '/employee_signup',
              ),
              _buildHomeButton(
                context,
                label: "👨‍💼 Admin Login",
                color: Colors.blue,
                routeName: '/admin_login',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeButton(
      BuildContext context, {
        required String label,
        required Color color,
        required String routeName,
      }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: () => Navigator.pushNamed(context, routeName),
        child: Text(label, style: TextStyle(fontSize: 16, color: Colors.white)),
      ),
    );
  }
}
