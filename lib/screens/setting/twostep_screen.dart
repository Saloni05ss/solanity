import 'package:flutter/material.dart';
import 'package:flutter_firebase_auth/models/user_model.dart';
import 'package:flutter_firebase_auth/services/auth_service.dart';

class TwostepScreen extends StatefulWidget {
  const TwostepScreen({super.key});

  @override
  State<TwostepScreen> createState() => _TwostepScreenState();
}

class _TwostepScreenState extends State<TwostepScreen> {
  final _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getUserData();
    setState(() {
      _currentUser = user;
      _isLoading = false;
    });
  }

  Future<void> _toggleTwoStep(bool value) async {
    setState(() => _isSaving = true);

    final error = await _authService.updateTwoStepVerification(value);

    setState(() => _isSaving = false);

    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      setState(() {
        _currentUser = UserModel(
          uid: _currentUser!.uid,
          email: _currentUser!.email,
          username: _currentUser!.username,
          fullName: _currentUser!.fullName,
          bio: _currentUser!.bio,
          profilePicUrl: _currentUser!.profilePicUrl,
          followers: _currentUser!.followers,
          following: _currentUser!.following,
          isPrivate: _currentUser!.isPrivate,
          twoStepVerification: value,
          createdAt: _currentUser!.createdAt,
        );
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(value
                ? 'Two-step verification enabled'
                : 'Two-step verification disabled'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Two-Step Verification'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Icon(
                  Icons.security,
                  size: 80,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Two-Step Verification',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Add an extra layer of security to your account by requiring a verification code in addition to your password.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                Card(
                  child: SwitchListTile(
                    title: const Text(
                      'Enable Two-Step Verification',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      'Use fingerprint, face recognition, or PIN to authenticate',
                    ),
                    value: _currentUser?.twoStepVerification ?? false,
                    onChanged: _isSaving ? null : _toggleTwoStep,
                    secondary: _isSaving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.fingerprint),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('How it works'),
                    subtitle: const Text(
                      'When enabled, you\'ll need to verify your identity using your device\'s biometrics or PIN after entering your password.',
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

