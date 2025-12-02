import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;
  bool _isUploadingImage = false;

  // === IMAGE UPLOAD DIALOG ===
  Future<void> _showImageSourceDialog() async {
    return showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Update Profile Photo',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
              _imageOptionTile(
                icon: Icons.camera_alt,
                title: 'Take Photo',
                color: Colors.blueAccent,
                onTap: () {
                  Navigator.pop(context);
                  _uploadProfilePicture(ImageSource.camera);
                },
              ),
              _imageOptionTile(
                icon: Icons.photo_library,
                title: 'Choose from Gallery',
                color: const Color(0xFF9440FB),
                onTap: () {
                  Navigator.pop(context);
                  _uploadProfilePicture(ImageSource.gallery);
                },
              ),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user?.uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox.shrink();
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  final imageUrl = data?['profileImageUrl'] ?? '';
                  if (imageUrl.isEmpty) return const SizedBox.shrink();

                  return _imageOptionTile(
                    icon: Icons.delete,
                    title: 'Remove Photo',
                    color: Colors.redAccent,
                    onTap: () {
                      Navigator.pop(context);
                      _removeProfilePicture();
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imageOptionTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: GoogleFonts.poppins(color: Colors.white),
      ),
      onTap: onTap,
    );
  }

  // === UPLOAD PROFILE IMAGE ===
  Future<void> _uploadProfilePicture(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (picked != null) {
        setState(() => _isUploadingImage = true);
        final file = File(picked.path);
        final ref = FirebaseStorage.instance
            .ref()
            .child('profile_images')
            .child('${user?.uid}.jpg');

        await ref.putFile(file);
        final downloadUrl = await ref.getDownloadURL();

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user?.uid)
            .update({'profileImageUrl': downloadUrl});

        if (mounted) {
          _showSuccessSnack("Profile picture updated successfully");
        }
      }
    } catch (e) {
      _showErrorSnack("Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _removeProfilePicture() async {
    try {
      setState(() => _isUploadingImage = true);
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('${user?.uid}.jpg');
      try {
        await ref.delete();
      } catch (_) {}
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .update({'profileImageUrl': ''});
      _showSuccessSnack("Profile picture removed");
    } catch (e) {
      _showErrorSnack("Error: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  void _showSuccessSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showErrorSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.redAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // === CHANGE PASSWORD DIALOG ===
  Future<void> _showChangePasswordDialog() async {
    final currentController = TextEditingController();
    final newController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Change Password',
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Current Password',
                hintStyle: TextStyle(color: Colors.white38),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newController,
              obscureText: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'New Password',
                hintStyle: TextStyle(color: Colors.white38),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              _changePassword(currentController.text, newController.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _changePassword(String currentPassword, String newPassword) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showErrorSnack("No user is currently signed in.");
      return;
    }

    try {
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      final reauth = await user.reauthenticateWithCredential(cred);
      await reauth.user!.updatePassword(newPassword);

      _showSuccessSnack("Password updated successfully!");
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        _showErrorSnack("Incorrect current password.");
      } else if (e.code == 'requires-recent-login') {
        _showErrorSnack("Please log in again to change your password.");
      } else {
        _showErrorSnack("Error: ${e.message}");
      }
    } catch (e) {
      _showErrorSnack("Error: ${e.toString()}");
    }
  }

  // === DELETE ACCOUNT ===
  Future<void> _deleteAccount() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Delete Account",
            style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to delete your account permanently?",
            style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).delete();
      await user?.delete();
      _showSuccessSnack("Account deleted successfully!");
    } catch (e) {
      _showErrorSnack("Error deleting account: ${e.toString()}");
    }
  }

  // === EDIT FIELD DIALOG ===
  Future<void> _showEditDialog({
    required String title,
    required String field,
    required String currentValue,
    required Function(String) onSave,
  }) async {
    final controller = TextEditingController(text: currentValue);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: "Enter new value",
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // === FIRESTORE UPDATE ===
  Future<void> _updateFirestoreField(String key, String value) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(user?.uid).update({key: value});
      _showSuccessSnack('$key updated successfully');
    } catch (e) {
      _showErrorSnack('Error: ${e.toString()}');
    }
  }

  // === MAIN BUILD ===
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: Text("My Profile",
            style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1E1E2E),
        elevation: 1,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: Colors.blueAccent));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['name'] ?? "Unknown";
          final username = data['username'] ?? "N/A";
          final email = user?.email ?? "N/A";
          final phone = data['phone'] ?? "N/A";
          final imageUrl = data['profileImageUrl'] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: Colors.white12,
                      backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                      child: _isUploadingImage
                          ? const CircularProgressIndicator(color: Colors.white)
                          : imageUrl.isEmpty
                              ? const Icon(Icons.person, size: 60, color: Colors.white70)
                              : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _showImageSourceDialog,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blueAccent, Color(0xFF9440FB)],
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(name,
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
                Text("@$username",
                    style: GoogleFonts.poppins(color: Colors.blueAccent, fontSize: 16)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _infoRow(Icons.email, 'Email', email),
                      const Divider(color: Colors.white10),
                      _infoRow(Icons.phone, 'Phone', phone),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Settings",
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                _settingsTile(Icons.person_outline, "Edit Name",
                    () => _showEditDialog(title: "Edit Name", field: "name", currentValue: name,
                        onSave: (val) => _updateFirestoreField("name", val))),
                _settingsTile(Icons.alternate_email, "Edit Username",
                    () => _showEditDialog(title: "Edit Username", field: "username", currentValue: username,
                        onSave: (val) => _updateFirestoreField("username", val))),
                _settingsTile(Icons.phone_outlined, "Edit Phone Number",
                    () => _showEditDialog(title: "Edit Phone", field: "phone", currentValue: phone,
                        onSave: (val) => _updateFirestoreField("phone", val))),

                if (user!.providerData.any((info) => info.providerId == 'password'))
                  _settingsTile(Icons.lock_outline, "Change Password", _showChangePasswordDialog),

                _settingsTile(Icons.delete_forever, "Delete Account", _deleteAccount),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.blueAccent, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
              Text(value,
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _settingsTile(IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.blueAccent),
        title:
            Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 15)),
        trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        onTap: onTap,
      ),
    );
  }
}
