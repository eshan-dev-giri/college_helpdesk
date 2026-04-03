import 'package:flutter/material.dart';

class AdminStudentProfileScreen extends StatelessWidget {
  final Map<String, dynamic> studentData;

  const AdminStudentProfileScreen({
    super.key,
    required this.studentData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Profile"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _row("Name", studentData["name"]),
                _row("Email", studentData["email"]),
                _row("Phone", studentData["phone"]),
                _row("Department", studentData["department"]),
                _row("Role", studentData["role"]),
                _row(
                  "Status",
                  studentData["blocked"] == true
                      ? "Blocked"
                      : "Active",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              "$title:",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(child: Text(value ?? "-")),
        ],
      ),
    );
  }
}
