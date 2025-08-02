import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'location_service.dart';

class AttendanceService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> markAttendance(String type) async {
    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final location = await LocationService().getCurrentLocation();

      await _db.collection('attendance').add({
        'uid': user.uid,
        'email': user.email,
        'type': type, // 'check-in' or 'check-out'
        'timestamp': Timestamp.now(),
        'location': {
          'latitude': location.latitude,
          'longitude': location.longitude,
        }
      });
    } catch (e) {
      print("Attendance error: $e");
      rethrow;
    }
  }
}
