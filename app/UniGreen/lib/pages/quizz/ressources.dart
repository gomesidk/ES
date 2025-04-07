import 'package:flutter/material.dart';

class WaterQuiz extends StatelessWidget {
  const WaterQuiz({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Water and Natural Resources Quiz')),
      body: const Center(
        child: Text('Water quiz content here'),
      ),
    );
  }
}
