import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

class AttendancePage extends StatefulWidget {
  final String employeeId;
  final String name;

  AttendancePage({required this.employeeId, required this.name});

  @override
  _AttendancePageState createState() => _AttendancePageState();
}

class _AttendancePageState extends State<AttendancePage> {
  bool isCheckedIn = false;
  String locationStatus = 'Not fetched yet';

  Future<void> checkInOrOut() async {
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    final now = DateTime.now();
    final today = "${now.year}-${now.month}-${now.day}";
    final docRef = FirebaseFirestore.instance
        .collection('attendance_logs')
        .doc('${widget.employeeId}-$today');

    final snapshot = await docRef.get();

    if (!snapshot.exists) {
      // Check-In
      await docRef.set({
        'employeeId': widget.employeeId,
        'name': widget.name,
        'date': Timestamp.fromDate(now),
        'checkInTime': Timestamp.fromDate(now),
        'location': GeoPoint(position.latitude, position.longitude),
      });
      setState(() {
        isCheckedIn = true;
        locationStatus = 'Checked In at ${position.latitude}, ${position.longitude}';
      });
    } else {
      // Check-Out
      await docRef.update({
        'checkOutTime': Timestamp.fromDate(now),
      });
      setState(() {
        isCheckedIn = false;
        locationStatus = 'Checked Out at ${position.latitude}, ${position.longitude}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Attendance")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(locationStatus),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: checkInOrOut,
              child: Text(isCheckedIn ? "Check Out" : "Check In"),
            ),
          ],
        ),
      ),
    );
  }
}
