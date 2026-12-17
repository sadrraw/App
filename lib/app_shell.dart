import 'package:flutter/material.dart';

import 'pages/chatbot_page.dart';
import 'pages/home_page.dart';
import 'pages/occasions_page.dart';
import 'pages/places_page.dart';
import 'pages/settings_page.dart';
import 'pages/shop_page.dart';
import 'widgets/bottom_nav_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  Section? _active;

  void _open(Section? section) {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => _active = section);
  }

  void _home() => _open(null);

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: _active == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _active != null) _home();
      },
      child: Scaffold(
        body: SafeArea(
          top: false,
          bottom: false,
          child: IndexedStack(
            index: (_active?.index ?? -1) + 1,
            children: [
              HomePage(onOpen: _open),
              ShopPage(onHome: _home),
              PlacesPage(onHome: _home),
              ChatbotPage(onHome: _home),
              OccasionsPage(onHome: _home),
              SettingsPage(onHome: _home),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: BottomNavBar(active: _active, onOpen: _open),
        ),
      ),
    );
  }
}
