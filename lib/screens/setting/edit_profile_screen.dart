import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_firebase_auth/models/user_model.dart';
import 'package:flutter_firebase_auth/services/auth_service.dart';
import 'package:flutter_firebase_auth/services/cloudinary_service.dart';
import 'package:get/get.dart';

class EditProfileScreen extends StatefulWidget {
  // We receive the current user so we can pre-fill all the fields
  final UserModel currentUser;

  const EditProfileScreen({super.key, required this.currentUser});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  late TextEditingController _fullNameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;

  File? _pickedImage;   // holds the image file the user chose from gallery
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill fields with current user data
    _fullNameController = TextEditingController(text: widget.currentUser.fullName);
    _usernameController = TextEditingController(text: widget.currentUser.username);
    _bioController      = TextEditingController(text: widget.currentUser.bio);
  }

  @override
  void dispose() {
    // Always dispose controllers to free memory
    _fullNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  // ── Opens phone gallery so user can choose a photo ──────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: ImageSource.gallery, // opens gallery (use .camera for camera)
      imageQuality: 80,            // compress to 80% quality (saves upload time)
      maxWidth: 800,               // resize so it's not a giant file
      maxHeight: 800,
    );

    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path); // convert XFile to a dart File
      });
    }
  }

  // ── Validates form, uploads image if needed, then saves to Firestore ────
  Future<void> _saveProfile() async {
    // validate() runs all the validator functions in the form
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      // Start with the existing profile picture URL
      String profilePicUrl = widget.currentUser.profilePicUrl;

      // If user picked a new image, upload it to Cloudinary first
      if (_pickedImage != null) {
        final uploadedUrl = await CloudinaryService.uploadImage(_pickedImage!);

        if (uploadedUrl == null) {
          _showSnack('Image upload failed. Please try again.', isError: true);
          setState(() => _isSaving = false);
          return;
        }

        profilePicUrl = uploadedUrl; // use the new Cloudinary URL
      }

      // Now save all text fields + the (possibly new) image URL to Firestore
      final error = await _authService.updateProfile(
        fullName:      _fullNameController.text.trim(),
        username:      _usernameController.text.trim().toLowerCase(),
        bio:           _bioController.text.trim(),
        profilePicUrl: profilePicUrl,
      );

      if (error != null) {
        _showSnack(error, isError: true);
      } else {
        _showSnack('Profile updated successfully!');
        // Pop back to ProfileScreen; passing true tells it to refresh data
        if (mounted) Get.back(result: true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          // Save button in the top-right corner of AppBar
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox(
                    width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // ── Profile picture: tappable circle that opens gallery ──
              GestureDetector(
                onTap: _isSaving ? null : _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: Colors.deepPurple.shade100,
                      // Show newly picked local image, OR existing network image, OR default icon
                      backgroundImage: _pickedImage != null
                          ? FileImage(_pickedImage!) as ImageProvider
                          : (widget.currentUser.profilePicUrl.isNotEmpty
                              ? NetworkImage(widget.currentUser.profilePicUrl)
                              : null),
                      child: _pickedImage == null &&
                              widget.currentUser.profilePicUrl.isEmpty
                          ? const Icon(Icons.person, size: 65, color: Colors.deepPurple)
                          : null,
                    ),
                    // Small camera icon badge over the avatar
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.deepPurple,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      padding: const EdgeInsets.all(6),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _isSaving ? null : _pickImage,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Choose from Gallery'),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),

              // ── Full Name field ──────────────────────────────────────
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                hint: 'Enter your full name',
                icon: Icons.person_outline,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Full name cannot be empty';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Username field ───────────────────────────────────────
              _buildTextField(
                controller: _usernameController,
                label: 'Username',
                hint: 'Enter a unique username',
                icon: Icons.alternate_email,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Username cannot be empty';
                  if (v.trim().contains(' '))        return 'Username cannot contain spaces';
                  if (v.trim().length < 3)           return 'Username must be at least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ── Bio field ────────────────────────────────────────────
              _buildTextField(
                controller: _bioController,
                label: 'Bio',
                hint: 'Tell people about yourself...',
                icon: Icons.info_outline,
                maxLines: 4,
                // no validator — bio is optional
              ),
              const SizedBox(height: 32),

              // ── Save button at bottom ────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Save Changes',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Reusable text field widget ─────────────────────────────────────────
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}