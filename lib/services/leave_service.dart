import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final CollectionReference leaveCollection =
      FirebaseFirestore.instance.collection('leave_requests');

  Future<void> submitLeaveRequest({
    required String leaveType,
    required String reason,
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    await leaveCollection.add({
      'leaveType': leaveType,
      'reason': reason,
      'fromDate': fromDate,
      'toDate': toDate,
      'status': 'Pending', // Default status
      'submittedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> submitPermissionRequest({
    required String employeeId,
    required String name,
    required String hours,
    required String reason,
  }) async {
    await _firestore.collection('permission_requests').add({
      'employeeId': employeeId,
      'name': name,
      'hours': hours,
      'reason': reason,
      'status': 'Pending',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
