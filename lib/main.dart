import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:offery/pages/home/home_page.dart';
import 'services/api_config.dart';

Future<void> main() async {
  await dotenv.load();
  ApiConfig.init();
  runApp(const StartApp());
}

class StartApp extends StatelessWidget {
  const StartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offery',
      home: HomePage(),
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
    );
  }
}
