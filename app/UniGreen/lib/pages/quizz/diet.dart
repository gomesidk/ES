import 'package:flutter/material.dart';

class DietQuiz extends StatelessWidget {
  const DietQuiz({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diet Quiz')),
      body: const Center(
        child: Text('Diet quiz content here'),
      ),
    );
  }
}
