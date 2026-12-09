import 'package:flutter/material.dart';

import '../../admin/pages/admin_home_page.dart';
import '../../guest/pages/guest_home_page.dart';
import '../../user/pages/login_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String guestHome = '/';
  static const String login = '/login';
  static const String adminHome = '/admin';

  static Map<String, WidgetBuilder> get routes => {
        guestHome: (_) => const GuestHomePage(),
        login: (_) => const LoginPage(),
        adminHome: (_) => const AdminHomePage(),
      };
}
