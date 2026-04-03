import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_escalated_resolve_screen.dart'; // ✅ IMPORTANT IMPORT

class AdminEscalatedComplaintsScreen extends StatelessWidget {
  const AdminEscalatedComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🚨 Escalated Complaints"),
        backgroundColor: Colors.red.shade700,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('complaints')
            .where('isEscalated', isEqualTo: true) // ✅ SAFE QUERY
            .snapshots(),
        builder: (context, snapshot) {
          // 🔄 LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ NO DATA
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No escalated complaints",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data =
              docs[index].data() as Map<String, dynamic>;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red, width: 1.5),
                  color: Colors.red.withOpacity(0.05),
                ),
                child: ListTile(
                  leading:
                  const Icon(Icons.warning, color: Colors.red),

                  // ✅ TAP TO RESOLVE SCREEN
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminEscalatedResolveScreen(
                              complaintId: docs[index].id,
                              data: data,
                            ),
                      ),
                    );
                  },

                  title: Text(
                    data['title'] ?? 'No title',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(data['description'] ?? ''),
                      const SizedBox(height: 6),
                      Text(
                        "Level: ${data['level'] ?? 1} | Status: ${data['status'] ?? 'Escalated'}",
                        style:
                        const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: Colors.red,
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
