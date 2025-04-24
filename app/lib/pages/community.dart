import 'package:flutter/material.dart';

class Comunity extends StatefulWidget {
  const Comunity({super.key});

  @override
  State<Comunity> createState() => _ComunityState();
}

class _ComunityState extends State<Comunity> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Community'),
        ),
        body: const Center(child: Text("Community"))
    );
  }
}
