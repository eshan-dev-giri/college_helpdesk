import 'package:flutter/material.dart';
import '../../services/complaint_service.dart';

class AddComplaintScreen extends StatefulWidget {
  const AddComplaintScreen({super.key});

  @override
  State<AddComplaintScreen> createState() => _AddComplaintScreenState();
}

class _AddComplaintScreenState extends State<AddComplaintScreen> {
  final titleController = TextEditingController();
  final descController = TextEditingController();

  String? selectedDepartment;
  bool loading = false;

  final List<String> departments = [
    "IT Department",
    "Administration",
    "Accounts",
    "Library",
    "Hostel",
    "Examination Cell",
    "Other",
  ];

  void _clearForm() {
    titleController.clear();
    descController.clear();
    setState(() => selectedDepartment = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Complaint cleared")),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Raise Complaint"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: "Clear Complaint",
            onPressed: loading
                ? null
                : () {
              if (titleController.text.isEmpty &&
                  descController.text.isEmpty &&
                  selectedDepartment == null) return;

              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Clear Complaint?"),
                  content: const Text(
                      "This will remove entered complaint details."),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _clearForm();
                      },
                      child: const Text(
                        "Clear",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // ================= TITLE =================
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Complaint Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            // ================= DEPARTMENT DROPDOWN =================
            DropdownButtonFormField<String>(
              value: selectedDepartment,
              items: departments
                  .map(
                    (dept) => DropdownMenuItem(
                  value: dept,
                  child: Text(dept),
                ),
              )
                  .toList(),
              onChanged: loading
                  ? null
                  : (value) {
                setState(() => selectedDepartment = value);
              },
              decoration: const InputDecoration(
                labelText: "Select Department",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            // ================= DESCRIPTION =================
            TextField(
              controller: descController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Complaint Description",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),

            // ================= BUTTONS =================
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.clear),
                    label: const Text("Clear"),
                    onPressed: loading ? null : _clearForm,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading
                          ? null
                          : () async {
                        if (titleController.text.isEmpty ||
                            descController.text.isEmpty ||
                            selectedDepartment == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                  "All fields including department are required"),
                            ),
                          );
                          return;
                        }

                        setState(() => loading = true);

                        try {
                          await ComplaintService().addComplaint(
                            title:
                            titleController.text.trim(),
                            description:
                            descController.text.trim(),
                            department:
                            selectedDepartment!, // 🔥 NEW
                            level: 1,
                            status: "Pending",
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                              Text("Complaint submitted successfully"),
                            ),
                          );

                          Navigator.pop(context);
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(e.toString())),
                          );
                        }

                        setState(() => loading = false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                          color: Colors.white)
                          : const Text("Submit"),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
