import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/favorites_provider.dart';
import 'providers/character_provider.dart';
import 'routes/app_routes.dart';
import 'screens/home_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/character_list_screen.dart';
import 'screens/character_form_screen.dart';
import 'screens/character_detail_screen.dart';
import 'screens/class_detail_screen.dart';
import 'screens/spell_detail_screen.dart';
import 'screens/monster_detail_screen.dart';
import 'screens/battle_simulator_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..loadFavorites(),
        ),
        ChangeNotifierProvider(
          create: (_) => CharacterProvider()..loadCharacters(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'D&D Codex',
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (_) => const HomeScreen(),
        AppRoutes.explore: (_) => const ExploreScreen(),
        AppRoutes.favorites: (_) => const FavoritesScreen(),
        AppRoutes.characterList: (_) => const CharacterListScreen(),
        AppRoutes.characterForm: (_) => const CharacterFormScreen(),
        AppRoutes.characterDetail: (_) => const CharacterDetailScreen(),
        AppRoutes.classDetail: (_) => const ClassDetailScreen(),
        AppRoutes.spellDetail: (_) => const SpellDetailScreen(),
        AppRoutes.monsterDetail: (_) => const MonsterDetailScreen(),
        AppRoutes.battle: (_) => const BattleSimulatorScreen(),
      },
    );
  }
}
