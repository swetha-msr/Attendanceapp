import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveStatusPage extends StatelessWidget {
  final String employeeId;

  LeaveStatusPage({required this.employeeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Leave & Permission Status')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('leave_requests')
            .where('employeeId', isEqualTo: employeeId)
            // Removed orderBy to prevent crash if 'timestamp' is missing
            .snapshots(),
        builder: (context, leaveSnapshot) {
          if (leaveSnapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (leaveSnapshot.hasError) {
            return Center(
                child: Text("Error loading leave data: ${leaveSnapshot.error}"));
          }

          final leaveDocs = leaveSnapshot.data?.docs ?? [];

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('permission_requests')
                .where('employeeId', isEqualTo: employeeId)
                // Removed orderBy here too
                .snapshots(),
            builder: (context, permissionSnapshot) {
              if (permissionSnapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }

              if (permissionSnapshot.hasError) {
                return Center(
                    child:
                        Text("Error loading permission data: ${permissionSnapshot.error}"));
              }

              final permissionDocs = permissionSnapshot.data?.docs ?? [];

              final allRequests = [
                ...leaveDocs.map((doc) => {
                      'type': 'Leave',
                      'status': doc['status'] ?? 'Pending',
                      'date': doc['timestamp'] != null
                          ? (doc['timestamp'] as Timestamp).toDate().toString().split(' ')[0]
                          : 'Unknown',
                    }),
                ...permissionDocs.map((doc) => {
                      'type': 'Permission',
                      'status': doc['status'] ?? 'Pending',
                      'date': doc['timestamp'] != null
                          ? (doc['timestamp'] as Timestamp).toDate().toString().split(' ')[0]
                          : 'Unknown',
                    }),
              ];

              if (allRequests.isEmpty) {
                return Center(child: Text("No leave or permission records found."));
              }

              return ListView.builder(
                itemCount: allRequests.length,
                itemBuilder: (context, index) {
                  final entry = allRequests[index];
                  return Card(
                    margin: EdgeInsets.all(10),
                    child: ListTile(
                      leading: Icon(
                        entry['type'] == 'Leave'
                            ? Icons.calendar_today
                            : Icons.timer,
                        color: Colors.blueAccent,
                      ),
                      title: Text("${entry['type']} - ${entry['date']}"),
                      trailing: Text(
                        entry['status'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: entry['status'] == 'Approved'
                              ? Colors.green
                              : (entry['status'] == 'Rejected'
                                  ? Colors.red
                                  : Colors.orange),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
