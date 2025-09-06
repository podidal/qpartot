import 'package:flutter/material.dart';

class RecordingScreen extends StatelessWidget {
  final String? preRecordedPath;

  const RecordingScreen({super.key, this.preRecordedPath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Record')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Recording Screen - TODO: Implement'),
            if (preRecordedPath != null)
              Text('Pre-recorded path: $preRecordedPath'),
          ],
        ),
      ),
    );
  }
}