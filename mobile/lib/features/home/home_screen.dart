import 'package:flutter/material.dart';

import '../../shared/widgets/coming_soon_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ana Sayfa')),
      body: const ComingSoonView(),
    );
  }
}
