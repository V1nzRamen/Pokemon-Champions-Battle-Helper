import 'package:flutter/material.dart';
import 'data/type_chart.dart';
import 'models/pokemon.dart';
import 'services/pokedex_service.dart';
import 'screens/main_menu_screen.dart';

void main() {
  runApp(const ChampionsHelperApp());
}

class ChampionsHelperApp extends StatelessWidget {
  const ChampionsHelperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '⚔ Pokemon Champions Battle Helper',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AppColors.bg,
        primaryColor: AppColors.accent,
        colorScheme: ThemeData.dark().colorScheme.copyWith(
              primary: AppColors.accent,
              secondary: AppColors.accent,
              surface: AppColors.panel,
            ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.white),
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: AppColors.text,
              displayColor: AppColors.text,
            ),
      ),
      home: const _PokedexLoader(),
    );
  }
}

class _PokedexLoader extends StatefulWidget {
  const _PokedexLoader();

  @override
  State<_PokedexLoader> createState() => _PokedexLoaderState();
}

class _PokedexLoaderState extends State<_PokedexLoader> {
  Map<String, Pokemon>? pokedex;
  String? error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await PokedexService.load();
      setState(() => pokedex = data);
    } catch (e) {
      setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: AppColors.bad, size: 40),
                const SizedBox(height: 12),
                const Text('Error loading pokedex.json',
                    style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(error!, style: const TextStyle(color: AppColors.textDim), textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      );
    }
    if (pokedex == null) {
      return const Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: CircularProgressIndicator(color: AppColors.accent)),
      );
    }
    return MainMenuScreen(pokedex: pokedex!);
  }
}
