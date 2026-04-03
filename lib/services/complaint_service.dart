import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ComplaintService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 📝 ADD COMPLAINT (WITH ALL REQUIRED FIELDS)
  Future<void> addComplaint({
    required String title,
    required String description,
    int level = 1,                 // 🔥 Inquiry Level
    String status = "Pending", required String department,     // 🔥 Complaint Status
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    await _firestore.collection('complaints').add({
      'title': title,
      'description': description,

      // 👤 USER INFO
      'userId': user.uid,
      'userEmail': user.email,

      // 🔥 ESCALATION RELATED (IMPORTANT)
      'level': level,
      'status': status,
      'isEscalated': false,          // ✅ ADDED
      'escalatedAt': null,           // ✅ OPTIONAL (future use)

      // ⏱ TIMESTAMP
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// 📄 GET LOGGED-IN USER COMPLAINTS
  Stream<QuerySnapshot> getUserComplaints() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    return _firestore
        .collection('complaints')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
