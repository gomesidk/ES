import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SureLogout extends StatefulWidget {
  const SureLogout({super.key});

  @override
  State<SureLogout> createState() => _surelogoutState();
}

class _surelogoutState extends State<SureLogout> {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirmation'),
      content: const Text('Are you sure you want to logout?'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.all<Color>(Colors.red),
          ),
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.of(context).pop();
          },
          child: const Text('Logout', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
