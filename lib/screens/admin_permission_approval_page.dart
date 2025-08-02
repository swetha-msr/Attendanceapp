import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPermissionApprovalPage extends StatelessWidget {
  const AdminPermissionApprovalPage({super.key});

  void updateStatus(String docId, String newStatus) {
    FirebaseFirestore.instance
        .collection('permission_requests')
        .doc(docId)
        .update({'status': newStatus});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Permission Requests (Admin)")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('permission_requests')
            .where('status', isEqualTo: 'Pending')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Text('No pending permission requests.'),
            );
          }

          final requests = snapshot.data!.docs;

          return ListView.builder(
            itemCount: requests.length,
            padding: const EdgeInsets.all(12),
            itemBuilder: (context, index) {
              final doc = requests[index];
              final data = doc.data() as Map<String, dynamic>;

              final employeeId = data['employeeId'] ?? '';
              final name = data['name'] ?? '';
              final hours = data['hours'] ?? '';
              final reason = data['reason'] ?? '';
              final timestamp = data['timestamp']?.toDate();

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Employee ID: $employeeId", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Name: $name"),
                      Text("Hours: $hours"),
                      Text("Reason: $reason"),
                      Text("Time: ${timestamp != null ? timestamp.toLocal().toString().split('.')[0] : 'N/A'}"),
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => updateStatus(doc.id, 'Approved'),
                            icon: Icon(Icons.check, color: Colors.white),
                            label: Text("Approve"),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          ),
                          SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: () => updateStatus(doc.id, 'Rejected'),
                            icon: Icon(Icons.close, color: Colors.white),
                            label: Text("Reject"),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                          ),
                        ],
                      )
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
