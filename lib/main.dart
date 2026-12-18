import 'package:flutter/material.dart';

import 'screens/predictions_screen.dart';
import 'screens/slips_screen.dart';
import 'theme.dart';

void main() => runApp(const WakamariaApp());

class WakamariaApp extends StatelessWidget {
  const WakamariaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wakamaria Point',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          PredictionsScreen(),
          SlipsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Palette.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          indicatorColor: Palette.green.withOpacity(0.12),
          height: 64,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.insights_outlined, color: Palette.muted),
              selectedIcon: Icon(Icons.insights, color: Palette.green),
              label: 'Predictions',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined, color: Palette.muted),
              selectedIcon: Icon(Icons.receipt_long, color: Palette.green),
              label: 'Slips',
            ),
          ],
        ),
      ),
    );
  }
}
