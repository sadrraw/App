import 'package:flutter/material.dart';
import 'theme.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const JazbehApp());
}

class JazbehApp extends StatelessWidget {
  const JazbehApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بهتر با هم',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      locale: const Locale('fa'),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomePage(),
    );
  }
}
