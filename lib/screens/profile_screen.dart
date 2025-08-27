import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });

      final auth = Provider.of<AuthProvider>(context, listen: false);
      await auth.updateProfileImage(_image!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final profile = auth.userProfile;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              await auth.signOut();
            },
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      extendBodyBehindAppBar: true,
      body: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              // Top cover image
              Container(
                height: 220,
                width: double.infinity,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/profile_bg.jpg"), // change your cover img
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                bottom: -40,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 60,
                    backgroundImage: _image != null
                        ? FileImage(_image!)
                        : (profile?["photoUrl"] != ""
                            ? NetworkImage(profile?["photoUrl"])
                            : null) as ImageProvider?,
                    child: (profile?["photoUrl"] == "" && _image == null)
                        ? const Icon(Icons.person, size: 50)
                        : null,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 60),
          Text(
            profile?["name"] ?? "",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(profile?["email"] ?? "", style: const TextStyle(color: Colors.grey)),
          Text(profile?["phone"] ?? "", style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 30),
          // Example extra options list
          Expanded(
            child: ListView(
              children: [
                const ListTile(leading: Icon(Icons.settings), title: Text("Settings")),
                const ListTile(leading: Icon(Icons.lock), title: Text("Privacy")),
                const ListTile(leading: Icon(Icons.help), title: Text("Help & Support")),
  ListTile(
              leading: const Icon(Icons.logout ),
              title: const Text("Logout"),
              onTap: () async {
                await auth.signOut();
              },
            ),              ],
            ),
          )
        ],
      ),
    );
  }
}
