import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminComplaintReviewScreen extends StatelessWidget {
  const AdminComplaintReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Review Complaints"),
        backgroundColor: Colors.indigo,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('complaints')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No complaints found"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              final doc = snapshot.data!.docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final bool isEscalated = data['isEscalated'] == true;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['title'] ?? 'No Title',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(data['description'] ?? ''),
                      const SizedBox(height: 10),

                      /// STATUS + LEVEL
                      Row(
                        children: [
                          _statusChip(data['status'] ?? 'Pending'),
                          const SizedBox(width: 8),
                          _levelChip(data['level'] ?? 1),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// ACTION BUTTONS
                      Row(
                        children: [
                          _actionButton(
                            label: "Resolve",
                            color: Colors.green,
                            onTap: () async {
                              await _updateAndAutoDelete(
                                context,
                                doc.id,
                                status: "Resolved",
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _actionButton(
                            label: "Reject",
                            color: Colors.red,
                            onTap: () async {
                              await _updateAndAutoDelete(
                                context,
                                doc.id,
                                status: "Rejected",
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      /// ESCALATION ROW
                      Row(
                        children: [
                          _actionButton(
                            label: "Level +1",
                            color: Colors.orange,
                            onTap: () {
                              _updateComplaint(
                                doc.id,
                                level: (data['level'] ?? 1) + 1,
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          if (!isEscalated)
                            _actionButton(
                              label: "Escalate",
                              color: Colors.deepOrange,
                              onTap: () async {
                                await _escalateComplaint(
                                  context,
                                  doc.id,
                                  currentLevel: data['level'] ?? 1,
                                );
                              },
                            ),
                        ],
                      ),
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

  /// 🔥 ESCALATE COMPLAINT
  Future<void> _escalateComplaint(
      BuildContext context,
      String docId, {
        required int currentLevel,
      }) async {
    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(docId)
        .update({
      'isEscalated': true,
      'status': 'Escalated',
      'level': currentLevel + 1,
      'escalatedAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Complaint escalated successfully"),
        backgroundColor: Colors.deepOrange,
      ),
    );
  }

  /// 🔄 UPDATE + AUTO DELETE
  Future<void> _updateAndAutoDelete(
      BuildContext context,
      String docId, {
        required String status,
      }) async {
    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(docId)
        .update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          status == "Resolved"
              ? "Complaint resolved & will be removed"
              : "Complaint rejected & will be removed",
        ),
        backgroundColor:
        status == "Resolved" ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));

    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(docId)
        .delete();
  }

  /// 🔄 UPDATE ONLY (LEVEL)
  Future<void> _updateComplaint(
      String docId, {
        int? level,
      }) async {
    await FirebaseFirestore.instance
        .collection('complaints')
        .doc(docId)
        .update({
      'level': level,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Widget _statusChip(String status) {
    Color color;

    switch (status) {
      case 'Resolved':
        color = Colors.green;
        break;
      case 'Rejected':
        color = Colors.red;
        break;
      case 'Escalated':
        color = Colors.deepOrange;
        break;
      default:
        color = Colors.orange;
    }

    return Chip(
      label: Text(status),
      backgroundColor: color.withOpacity(0.15),
      labelStyle: TextStyle(color: color),
    );
  }

  Widget _levelChip(int level) {
    return Chip(
      label: Text("Level $level"),
      backgroundColor: Colors.indigo.withOpacity(0.15),
      labelStyle: const TextStyle(color: Colors.indigo),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
        child: Text(label),
      ),
    );
  }
}
