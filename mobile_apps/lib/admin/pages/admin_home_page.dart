import 'package:flutter/material.dart';

import '../../core/navigation/app_routes.dart';

/// Placeholder Admin Home. Fitur CRUD adalah tanggung jawab Anggota 3.
class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Admin Home',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              const Text('Halaman ini masih placeholder.'),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.guestHome,
                  (route) => false,
                ),
                child: const Text('Kembali ke Guest Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
