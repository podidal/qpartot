import 'package:flutter/material.dart';

class TrainingSessionScreen extends StatelessWidget {
  final Map<String, dynamic>? config;

  const TrainingSessionScreen({super.key, this.config});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Training Session')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Training Session Screen - TODO: Implement'),
            if (config != null)
              Text('Config: ${config.toString()}'),
          ],
        ),
      ),
    );
  }
}