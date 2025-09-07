import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:offery/pages/home/home_page.dart';

class LogoutButton extends StatelessWidget {
  final String label;
  final ButtonStyle? style;

  const LogoutButton({super.key, this.label = 'Logout', this.style});

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    navigator.pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomePage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: style,
      onPressed: () => _logout(context),
      child: Text(label),
    );
  }
}
