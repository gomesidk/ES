import 'package:flutter/material.dart';

class WasteQuiz extends StatelessWidget {
  const WasteQuiz({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Waste and Recycling Quiz')),
      body: const Center(
        child: Text('Waste quiz content here'),
      ),
    );
  }
}
