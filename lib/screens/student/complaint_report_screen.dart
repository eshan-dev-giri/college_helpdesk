import 'package:flutter/material.dart';

class ComplaintReportsScreen extends StatelessWidget {
  const ComplaintReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        title: const Text("Complaint Reports"),
        backgroundColor: const Color(0xFF6D28D9),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: const [
          _ReportCard("Total", "12"),
          _ReportCard("Pending", "4"),
          _ReportCard("Resolved", "8"),
          _ReportCard("Rejected", "0"),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String title;
  final String value;

  const _ReportCard(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value,
              style:
              const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(title),
        ],
      ),
    );
  }
}
