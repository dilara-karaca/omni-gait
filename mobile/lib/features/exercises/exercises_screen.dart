import 'package:flutter/material.dart';

import '../../shared/widgets/coming_soon_view.dart';

class ExercisesScreen extends StatelessWidget {
  const ExercisesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Egzersizler')),
      body: const ComingSoonView(),
    );
  }
}
