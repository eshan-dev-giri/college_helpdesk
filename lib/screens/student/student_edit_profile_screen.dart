import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StudentEditProfileScreen extends StatefulWidget {
  const StudentEditProfileScreen({super.key});

  @override
  State<StudentEditProfileScreen> createState() =>
      _StudentEditProfileScreenState();
}

class _StudentEditProfileScreenState extends State<StudentEditProfileScreen> {
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final departmentController = TextEditingController();

  final user = FirebaseAuth.instance.currentUser;
  bool loading = false;

  File? _imageFile;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (user == null) return;

    nameController.text = user!.displayName ?? "";

    final doc = await FirebaseFirestore.instance
        .collection('students')
        .doc(user!.uid)
        .get();

    if (doc.exists) {
      final data = doc.data()!;
      phoneController.text = data['phone'] ?? "";
      departmentController.text = data['department'] ?? "";
    }
  }

  /// 📸 PICK IMAGE
  Future<void> _pickImage() async {
    final picked =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);

    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  /// 💾 SAVE PROFILE
  Future<void> _updateProfile() async {
    if (nameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        departmentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    try {
      setState(() => loading = true);

      String? photoUrl = user!.photoURL;

      /// 🔹 Upload profile image if selected
      if (_imageFile != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('profile_photos')
            .child('${user!.uid}.jpg');

        await ref.putFile(_imageFile!);
        photoUrl = await ref.getDownloadURL();

        await user!.updatePhotoURL(photoUrl);
      }

      /// 🔹 Update name in Auth
      await user!.updateDisplayName(nameController.text.trim());
      await user!.reload();

      /// 🔹 Update Firestore
      await FirebaseFirestore.instance
          .collection('students')
          .doc(user!.uid)
          .update({
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'department': departmentController.text.trim(),
        'photoUrl': photoUrl,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update profile")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = user?.photoURL;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                /// 👤 PROFILE PHOTO
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.indigo.shade100,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (photoUrl != null
                          ? NetworkImage(photoUrl)
                          : null) as ImageProvider?,
                      child: photoUrl == null && _imageFile == null
                          ? const Icon(Icons.person, size: 50)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        child: const CircleAvatar(
                          radius: 16,
                          backgroundColor: Colors.indigo,
                          child: Icon(Icons.camera_alt,
                              size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                _field(nameController, "Full Name", Icons.person_outline),
                const SizedBox(height: 14),

                _field(phoneController, "Phone Number", Icons.phone_outlined),
                const SizedBox(height: 14),

                _field(departmentController, "Department",
                    Icons.apartment_outlined),
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: loading ? null : _updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Save Changes"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
