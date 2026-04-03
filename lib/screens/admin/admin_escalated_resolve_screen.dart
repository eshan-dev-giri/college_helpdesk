import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminEscalatedResolveScreen extends StatelessWidget {
  final String complaintId;
  final Map<String, dynamic> data;

  const AdminEscalatedResolveScreen({
    super.key,
    required this.complaintId,
    required this.data,
  });

  /// 🔄 UPDATE STATUS
  Future<void> _updateStatus(
      BuildContext context, {
        required String status,
        bool escalateFurther = false,
      }) async {
    final user = FirebaseAuth.instance.currentUser;

    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(complaintId)
        .update({
      'status': status,
      'resolvedBy': user?.email ?? 'admin',
      'resolvedAt': FieldValue.serverTimestamp(),
      if (escalateFurther) 'level': (data['level'] ?? 1) + 1,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == "Resolved"
              ? "Complaint resolved successfully"
              : status == "Rejected"
              ? "Complaint rejected"
              : "Complaint escalated further",
        ),
        backgroundColor:
        status == "Resolved" ? Colors.green : Colors.red,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🚨 Escalated Complaint"),
        backgroundColor: Colors.red.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔥 COMPLAINT CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['title'] ?? 'No title',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(data['description'] ?? ''),
                  const SizedBox(height: 12),
                  Text(
                    "Level: ${data['level']} | Status: ${data['status']}",
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            /// 🔘 ACTION BUTTONS
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle),
                label: const Text("Resolve Complaint"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () =>
                    _updateStatus(context, status: "Resolved"),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.close),
                label: const Text("Reject Complaint"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () =>
                    _updateStatus(context, status: "Rejected"),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.trending_up),
                label: const Text("Escalate Further"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () => _updateStatus(
                  context,
                  status: "Escalated",
                  escalateFurther: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
