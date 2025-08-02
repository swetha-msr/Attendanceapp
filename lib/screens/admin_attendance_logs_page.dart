import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminAttendanceLogsPage extends StatelessWidget {
  const AdminAttendanceLogsPage({super.key});

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return '—';
    return DateFormat('dd MMM yyyy, hh:mm a').format(timestamp.toDate());
  }

  String formatLocation(GeoPoint? location) {
    if (location == null) return '—';
    return '${location.latitude.toStringAsFixed(2)}° N, ${location.longitude.toStringAsFixed(2)}° E';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Attendance Logs")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('attendance_logs')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No attendance records found.'));
          }

          final logs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: logs.length,
            padding: EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final data = logs[index].data() as Map<String, dynamic>;

              final name = data['name'] ?? '—';
              final empId = data['employeeId'] ?? '—';
              final checkIn = formatTimestamp(data['checkInTime']);
              final checkOut = formatTimestamp(data['checkOutTime']);
              final date = formatTimestamp(data['date']);
              final location = formatLocation(data['location']);

              return Card(
                margin: EdgeInsets.only(bottom: 12),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  title: Text('$name ($empId)', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Date: $date'),
                      Text('Check-In: $checkIn'),
                      Text('Check-Out: $checkOut'),
                      Text('Location: $location'),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
