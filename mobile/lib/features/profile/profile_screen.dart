import 'package:flutter/material.dart';

import '../../shared/widgets/coming_soon_view.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: const ComingSoonView(),
    );
  }
}
