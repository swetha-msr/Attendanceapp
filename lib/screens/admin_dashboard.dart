import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatelessWidget {
  void approveLeave(String docId) {
    FirebaseFirestore.instance
        .collection('leave_requests')
        .doc(docId)
        .update({'status': 'Approved'});
  }

  void rejectLeave(String docId) {
    FirebaseFirestore.instance
        .collection('leave_requests')
        .doc(docId)
        .update({'status': 'Rejected'});
  }

  void approvePermission(String docId) {
    FirebaseFirestore.instance
        .collection('permission_requests')
        .doc(docId)
        .update({'status': 'Approved'});
  }

  void rejectPermission(String docId) {
    FirebaseFirestore.instance
        .collection('permission_requests')
        .doc(docId)
        .update({'status': 'Rejected'});
  }

  Widget buildRequestList(QuerySnapshot snapshot, String type) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: snapshot.docs.length,
      itemBuilder: (context, index) {
        final doc = snapshot.docs[index];
        final data = doc.data() as Map<String, dynamic>;

        return Card(
          margin: EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            title: Text(
              "${data['name']} - ${type == 'leave' ? data['leaveType'] : '${data['hours']} hrs'}",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(data['reason']),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(Icons.check, color: Colors.green),
                  onPressed: () => type == 'leave'
                      ? approveLeave(doc.id)
                      : approvePermission(doc.id),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: Colors.red),
                  onPressed: () => type == 'leave'
                      ? rejectLeave(doc.id)
                      : rejectPermission(doc.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildAttendanceList(QuerySnapshot snapshot) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: snapshot.docs.length,
      itemBuilder: (context, index) {
        final data = snapshot.docs[index].data() as Map<String, dynamic>;
        return Card(
          child: ListTile(
            title: Text("${data['name']} (${data['employeeId']})"),
            subtitle: Text(
              "Check-in: ${data['checkInTime']?.toDate()?.toLocal().toString().split('.')[0] ?? '-'}\n"
              "Check-out: ${data['checkOutTime']?.toDate()?.toLocal().toString().split('.')[0] ?? '-'}",
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Admin Dashboard"),
          bottom: TabBar(
            tabs: [
              Tab(text: "Leave Requests"),
              Tab(text: "Permission"),
              Tab(text: "Attendance"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Leave Requests Tab
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('leave_requests')
                  .orderBy('submittedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                return buildRequestList(snapshot.data!, 'leave');
              },
            ),
            // Permission Requests Tab
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('permission_requests')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                return buildRequestList(snapshot.data!, 'permission');
              },
            ),
            // Attendance Tab
            StreamBuilder(
              stream: FirebaseFirestore.instance
                  .collection('attendance_logs')
                  .orderBy('date', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                return buildAttendanceList(snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }
}
