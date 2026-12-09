import 'package:flutter/material.dart';

import 'core/navigation/app_routes.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const NewsPortalApp());
}

class NewsPortalApp extends StatelessWidget {
  const NewsPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NewsPortal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.guestHome,
      routes: AppRoutes.routes,
    );
  }
}
