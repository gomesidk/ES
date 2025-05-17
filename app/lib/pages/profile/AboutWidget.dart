import 'package:flutter/material.dart';

class AboutWidget extends StatelessWidget {
  const AboutWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(), // Fecha ao tocar fora
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: GestureDetector(
            child: Container(
              width: 370,
              decoration: BoxDecoration(
                color: const Color(0xD814181B),
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(200),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 200,
                        height: 200,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'This app was developed by a team of five students from FEUP with a singular mission: to contribute to a more sustainable planet.\n\n'
                          'Our goal is to empower users with the tools and knowledge needed to track, understand, and reduce their carbon footprint.\n\n'
                          'By providing insightful data and actionable recommendations, we aim to inspire individuals to make informed choices that lead to a greener and more responsible lifestyle.\n\n'
                          'Together, we can take meaningful steps toward a healthier planet for future generations. 🌍💚',
                      textAlign: TextAlign.justify,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
