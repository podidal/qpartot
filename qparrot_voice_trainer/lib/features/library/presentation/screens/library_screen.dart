import 'package:flutter/material.dart';

class LibraryScreen extends StatelessWidget {
  final String? selectedPhraseId;

  const LibraryScreen({super.key, this.selectedPhraseId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Library Screen - TODO: Implement'),
            if (selectedPhraseId != null)
              Text('Selected phrase ID: $selectedPhraseId'),
          ],
        ),
      ),
    );
  }
}