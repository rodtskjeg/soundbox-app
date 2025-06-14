import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'controllers/app_state.dart';

void main() {
  runApp(const SoundCollectorApp());
}

class SoundCollectorApp extends StatelessWidget {
  const SoundCollectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppState(),
      child: CupertinoApp(
        title: 'Sound Collector',
        theme: const CupertinoThemeData(
          primaryColor: CupertinoColors.systemBlue,
          brightness: Brightness.light,
          scaffoldBackgroundColor: CupertinoColors.systemBackground,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
