import 'package:flutter/material.dart';
import '../models/profile.dart';
import '../services/profile_service.dart';
import '../screens/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Profile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    final profile = await ProfileService(supabase).getProfile();
    setState(() {
      _profile = profile;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_profile?.avatarUrl != null)
            CircleAvatar(
              radius: 45,
              backgroundImage: NetworkImage(_profile!.avatarUrl!),
            ),
          const SizedBox(height: 16),
          Text('Name: ${_profile?.name ?? 'N/A'}'),
          const SizedBox(height: 8),
          Text('Email: ${_profile?.email ?? 'N/A'}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              final updated = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                  builder: (context) => EditProfileScreen(profile: _profile!),
                ),
              );
              
              if (updated == true) {
                _loadProfile(); // Reload profile after update
              }
            },
            child: const Text('Edit Profile'),
          ),
        ],
      ),
    );
  }
} 