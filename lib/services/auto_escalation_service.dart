import 'package:cloud_firestore/cloud_firestore.dart';

class AutoEscalationService {
  static Future<void> runAutoEscalation() async {
    final now = DateTime.now();

    final snapshot = await FirebaseFirestore.instance
        .collection('complaints')
        .where('status', isEqualTo: 'Pending')
        .get();

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final createdAt = (data['createdAt'] as Timestamp).toDate();

      final diff = now.difference(createdAt).inHours;

      if (diff >= 48) {
        await doc.reference.update({
          "level": (data['level'] ?? 1) + 1,
          "isEscalated": true,
          "status": "Escalated",
          "escalatedAt": FieldValue.serverTimestamp(),
        });
      }
    }
  }
}
