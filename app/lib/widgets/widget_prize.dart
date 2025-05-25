import 'package:flutter/material.dart';

class PrizeWidget extends StatelessWidget {
  final String prizeName;
  final int pointsNeeded;
  final int currentPoints; // New parameter
  final Function(String, int) onClaim; // Callback to handle the prize redemption

  const PrizeWidget({
    Key? key,
    required this.prizeName,
    required this.pointsNeeded,
    required this.currentPoints,  // required
    required this.onClaim, // Required callback
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Calculate progress value between 0 and 1
    final progress = (currentPoints / pointsNeeded).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            prizeName,
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$pointsNeeded points',
            style: const TextStyle(
              color: Colors.green,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.green.shade100,
              color: Colors.green.shade700,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(progress * 100).toStringAsFixed(0)}% completed',
            style: TextStyle(
              color: Colors.green.shade800,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          // Check if the user has enough points
          if (currentPoints >= pointsNeeded)
            ElevatedButton(
              onPressed: () {
                // Call the redemption function
                onClaim(prizeName, pointsNeeded); // Call the passed callback
              },
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white, backgroundColor: Colors.green, // Text color
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Claim Prize'),
            ),
        ],
      ),
    );
  }
}
