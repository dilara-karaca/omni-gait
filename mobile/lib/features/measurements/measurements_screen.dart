import 'package:flutter/material.dart';

import '../../shared/widgets/coming_soon_view.dart';

class MeasurementsScreen extends StatelessWidget {
  const MeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ölçümler')),
      body: const ComingSoonView(),
    );
  }
}
