import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/home_shell_page.dart';
import 'providers/drink_points_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DrinkPointsApp());
}

class DrinkPointsApp extends StatelessWidget {
  const DrinkPointsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DrinkPointsProvider()..loadFromStorage(),
      child: MaterialApp(
        title: '飲品集點管家',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8C5332),
          ),
          scaffoldBackgroundColor: const Color(0xFFFAF7F2),
        ),
        home: const HomeShellPage(),
      ),
    );
  }
}
