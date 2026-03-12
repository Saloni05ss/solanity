import 'package:flutter/material.dart';
import 'package:flutter_firebase_auth/constants/app_routes.dart';
import 'package:flutter_firebase_auth/models/user_model.dart';
import 'package:flutter_firebase_auth/services/auth_service.dart';
import 'package:get/get.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  UserModel? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await _authService.getUserData();
    setState(() {
      _currentUser = user;
      _isLoading = false;
    });
  }

  Future<void> _openEditProfile() async {
  if (_currentUser == null) return;

  // Navigate to /edit-profile and pass currentUser as arguments
  // await waits for the screen to close and captures what it returned
  final refreshNeeded = await Get.toNamed(
    AppRoutes.editProfile,
    arguments: _currentUser, // ← passed via Get.arguments
  );

  // If user saved changes, reload profile data
  if (refreshNeeded == true) {
    setState(() => _isLoading = true);
    await _loadUserData();
  }
}

  void _onMenuSelected(String value) {
    if (value == 'two_step') {
      Navigator.pushNamed(context, AppRoutes.twostep);
    }
    if (value == 'edit profile') {
      _openEditProfile();
    }
    if (value == 'logout') {
      _authService.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Solanity'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: _onMenuSelected,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'two_step',
                child: Row(
                  children: [
                    Icon(Icons.security),
                    SizedBox(width: 12),
                    Text('Two Step Verification'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
const PopupMenuItem(
                value: 'edit profile',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Colors.blue),
                    SizedBox(width: 12),
                    Text('Edit Profile', style: TextStyle(color: Colors.blue)),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.deepPurple,
                    backgroundImage: _currentUser?.profilePicUrl != null &&
                            _currentUser!.profilePicUrl.isNotEmpty
                        ? NetworkImage(_currentUser!.profilePicUrl)
                        : null,
                    child: _currentUser?.profilePicUrl == null ||
                            _currentUser!.profilePicUrl.isEmpty
                        ? const Icon(Icons.person, size: 60, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _currentUser?.fullName ?? 'No Name',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '@${_currentUser?.username ?? 'username'}',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentUser?.email ?? 'No Email',
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Bio',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text(
                            _currentUser?.bio ?? 'No bio yet',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard('Followers',
                          _currentUser?.followers.length.toString() ?? '0'),
                      _buildStatCard('Following',
                          _currentUser?.following.length.toString() ?? '0'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        _currentUser?.twoStepVerification == true
                            ? Icons.lock
                            : Icons.lock_open,
                        color: _currentUser?.twoStepVerification == true
                            ? Colors.green
                            : Colors.grey,
                      ),
                      title: const Text('Two-Step Verification'),
                      subtitle: Text(
                        _currentUser?.twoStepVerification == true
                            ? 'Enabled'
                            : 'Disabled',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.twostep);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}