import 'package:flutter/material.dart';

class EnergyQuiz extends StatelessWidget {
  const EnergyQuiz({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Energy Consumption Quiz')),
      body: const Center(
        child: Text('Energy quiz content here'),
      ),
    );
  }
}
