import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EscalationReportScreen extends StatelessWidget {
  const EscalationReportScreen({super.key});

  Future<int> _countEscalated() async {
    final snap = await FirebaseFirestore.instance
        .collection('complaints')
        .where('isEscalated', isEqualTo: true)
        .get();
    return snap.docs.length;
  }

  Future<int> _countResolved() async {
    final snap = await FirebaseFirestore.instance
        .collection('complaints')
        .where('status', isEqualTo: 'Resolved')
        .get();
    return snap.docs.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("📊 Escalation Reports"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _reportCard(
              title: "Total Escalated Complaints",
              future: _countEscalated(),
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            _reportCard(
              title: "Resolved Complaints",
              future: _countResolved(),
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportCard({
    required String title,
    required Future<int> future,
    required Color color,
  }) {
    return FutureBuilder<int>(
      future: future,
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: color.withOpacity(0.1),
          ),
          child: Row(
            children: [
              Icon(Icons.bar_chart, color: color, size: 40),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    count.toString(),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }
}
