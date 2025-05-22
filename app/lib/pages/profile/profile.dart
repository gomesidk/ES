import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../events/prizes.dart';
import 'about.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'menu/menu.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String imageUrl = 'https://cdn.iconscout.com/icon/free/png-256/free-flutter-2038877-1720090.png?f=webp';
  String name = 'User123';
  String email = 'jonh.doe@gmail.com';
  String creationDate = '${DateTime.now()}';

  final ImagePicker _picker = ImagePicker();
  User? user = FirebaseAuth.instance.currentUser;

  User? currentUser;
  bool isLoading = true;

  Future<void> _pickAndUploadImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null || user == null) return;

    final file = File(pickedFile.path);
    final userId = user!.uid;

    try {
      final ref = FirebaseStorage.instance.ref().child('users/$userId.jpg');
      await ref.putFile(file);
      final imageUrl = await ref.getDownloadURL();

      await user!.updatePhotoURL(imageUrl);
      await FirebaseAuth.instance.currentUser!.reload();

      setState(() {
        user = FirebaseAuth.instance.currentUser;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error uploading image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to upload profile image')),
      );
    }
  }

  Future<Map<String, dynamic>?> _fetchFirstReward() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('rewards')
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      return snapshot.docs.first.data();
    }

    return null;
  }

  Future<void> _loadUserInfo() async {
    if (user != null) {
      try {
        DocumentSnapshot userInfo = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();

        if (userInfo.exists) {
          setState(() {
            name = userInfo['display_name'] ?? 'User123';
            email = userInfo['email'] ?? 'john.doe@gmail.com';
            creationDate = userInfo['created_time']?.toString() ??
                DateTime.now().toString();
          });
        } else {
          // Optionally handle missing user doc
          print("User document does not exist.");
        }
      } catch (e) {
        print("Error fetching user info from Firestore: $e");
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF011526),
        automaticallyImplyLeading: false,
        title: const Text('UNI GREEN',
          style: const TextStyle(
          color: Colors.greenAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MenuPage()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF011526),
                Color(0xFF012E40),
                Color(0xFF025959),
                Color(0xFF02735E),
                Color(0xFF038C65),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          radius: 50,
                          backgroundImage: user?.photoURL != null
                              ? NetworkImage(user!.photoURL!)
                              : null,
                          child: user?.photoURL == null
                              ? const Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.grey,
                          )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: _pickAndUploadImage,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.teal,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.edit, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name, style: const TextStyle(
                          fontSize: 25, color: Colors.white)),
                    ],
                  ),
                  const Divider(color: Colors.transparent),
                  const Divider(color: Colors.transparent),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),
                      const Text(
                        'ACCOUNT INFO',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 14),
                      const Divider(color: Colors.white),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Email:', style: TextStyle(
                              color: Colors.white)),
                          Text(email, style: const TextStyle(
                              color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Created:', style: TextStyle(
                              color: Colors.white)),
                          Text(creationDate, style: const TextStyle(
                              color: Colors.white)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Divider(color: Colors.white),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const Prizes()),
                            );
                          },
                          child: Container(
                            width: double.infinity, // 👈 Full width
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center, // 👈 Center column content
                              children: [
                                const Text(
                                  'Rewards',
                                  textAlign: TextAlign.center, // 👈 Center the text
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                FutureBuilder<Map<String, dynamic>?>(
                                  future: _fetchFirstReward(),
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                      return const Center(child: CircularProgressIndicator());
                                    }

                                    if (!snapshot.hasData || snapshot.data == null) {
                                      return const Text('No rewards available.');
                                    }
                                    //Todo: alterar as informções da firebase
                                    final reward = snapshot.data!;
                                    final title = reward['name'] ?? 'Unnamed Reward';
                                    final description = reward['description'] ?? 'No description';

                                    return Card(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      child: ListTile(
                                        leading: const Icon(Icons.card_giftcard, color: Colors.green),
                                        title: Text(title),
                                        subtitle: Text(description),
                                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 6,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildProfileButton(
                                context,
                                iconPath: 'assets/images/info.png',
                                text: 'About',
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: true, // permite fechar ao tocar fora
                                    barrierColor: Colors.black54, // cor de fundo escura
                                    builder: (BuildContext context) {
                                      return const Dialog(
                                        backgroundColor: Colors.transparent, // para transparência total
                                        insetPadding: EdgeInsets.all(16), // margem do popup
                                        child: AboutWidget(),
                                      );
                                    },
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              _buildProfileButton(
                                context,
                                iconPath: 'assets/images/version.png',
                                text: 'Version',
                                trailing: const Text(
                                  'v2.0.0',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileButton(
      BuildContext context, {
        required String iconPath,
        required String text,
        VoidCallback? onTap,
        Widget? trailing,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.transparent,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset(iconPath, width: 24, height: 24),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

}