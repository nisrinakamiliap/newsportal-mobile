
import 'package:flutter/material.dart';

import '../../admin/pages/admin_home_page.dart';
import '../../guest/pages/guest_home_page.dart';
import '../../guest/pages/search_page.dart';
import '../../user/pages/login_page.dart';
import '../../user/pages/member_home_page.dart';
import '../../user/pages/register_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String guestHome = '/';
  static const String search = '/search';
  static const String login = '/login';
  static const String adminHome = '/admin';
  static const String memberHome = '/member';
  static const String register = '/register';

  static Map<String, WidgetBuilder> get routes => {
        guestHome: (_) => const GuestHomePage(),
        search: (_) => const SearchPage(),
        login: (_) => const LoginPage(),
        register: (_) => const RegisterPage(),

        adminHome: (context) {
          final token =
              ModalRoute.of(context)!.settings.arguments as String;

          return AdminHomePage(token: token);
        },

        memberHome: (context) {
          final token =
              ModalRoute.of(context)!.settings.arguments as String;

          return MemberHomePage(token: token);
        },
      };
}
