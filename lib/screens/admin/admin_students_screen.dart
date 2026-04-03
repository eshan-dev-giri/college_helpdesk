import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_student_profile_screen.dart';

class AdminStudentsScreen extends StatefulWidget {
  const AdminStudentsScreen({super.key});

  @override
  State<AdminStudentsScreen> createState() => _AdminStudentsScreenState();
}

class _AdminStudentsScreenState extends State<AdminStudentsScreen> {
  String search = "";
  String selectedDepartment = "All";

  final List<String> departments = [
    "All",
    "CSE",
    "IT",
    "ECE",
    "ME",
    "Civil",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Students"),
        backgroundColor: Colors.indigo,
      ),
      body: Column(
        children: [
          /// 🔍 SEARCH
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search by name or email",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) {
                setState(() => search = v.toLowerCase());
              },
            ),
          ),

          /// 🏫 DEPARTMENT FILTER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonFormField<String>(
              value: selectedDepartment,
              items: departments
                  .map(
                    (d) => DropdownMenuItem(
                  value: d,
                  child: Text(d),
                ),
              )
                  .toList(),
              onChanged: (v) {
                setState(() => selectedDepartment = v!);
              },
              decoration: InputDecoration(
                labelText: "Department",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          /// 👥 STUDENTS LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("users")
                  .where("role", isEqualTo: "student")
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final students = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final name =
                  (data["name"] ?? "").toString().toLowerCase();
                  final email =
                  (data["email"] ?? "").toString().toLowerCase();
                  final dept = data["department"] ?? "";

                  final matchesSearch =
                      name.contains(search) || email.contains(search);

                  final matchesDept = selectedDepartment == "All"
                      ? true
                      : dept == selectedDepartment;

                  return matchesSearch && matchesDept;
                }).toList();

                if (students.isEmpty) {
                  return const Center(
                      child: Text("No students found"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final doc = students[index];
                    final data =
                    doc.data() as Map<String, dynamic>;

                    final bool blocked =
                        data["blocked"] == true;

                    return Card(
                      elevation: 3,
                      margin:
                      const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: blocked
                              ? Colors.red.shade100
                              : Colors.indigo.shade100,
                          child: Icon(
                            blocked
                                ? Icons.block
                                : Icons.person,
                            color: Colors.indigo,
                          ),
                        ),
                        title: Text(data["name"] ?? ""),
                        subtitle: Text(
                            "${data["email"]}\n${data["department"]}"),
                        isThreeLine: true,
                        trailing: PopupMenuButton(
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              child: const Text("View Profile"),
                              onTap: () {
                                Future.delayed(
                                  Duration.zero,
                                      () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AdminStudentProfileScreen(
                                              studentData: data,
                                            ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                            PopupMenuItem(
                              child: Text(
                                  blocked ? "Unblock" : "Block"),
                              onTap: () {
                                FirebaseFirestore.instance
                                    .collection("users")
                                    .doc(doc.id)
                                    .update({
                                  "blocked": !blocked,
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
