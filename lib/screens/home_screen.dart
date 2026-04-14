import 'package:flutter/material.dart';
import '../routes/app_routes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _buildActionCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String route,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, route),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(radius: 24, child: Icon(icon)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('D&D Codex')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/dnd_banner.png',
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Seu grimório digital de D&D',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Explore classes, magias e monstros. Crie personagens, favorite conteúdos e simule batalhas.',
              style: TextStyle(fontSize: 15, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            _buildActionCard(
              context: context,
              title: 'Explorar conteúdo',
              subtitle: 'Busque classes, magias e monstros',
              icon: Icons.travel_explore,
              route: AppRoutes.explore,
            ),
            _buildActionCard(
              context: context,
              title: 'Favoritos',
              subtitle: 'Veja seus itens favoritados',
              icon: Icons.favorite,
              route: AppRoutes.favorites,
            ),
            _buildActionCard(
              context: context,
              title: 'Personagens',
              subtitle: 'Crie e gerencie fichas',
              icon: Icons.badge,
              route: AppRoutes.characterList,
            ),
            _buildActionCard(
              context: context,
              title: 'Simulador de batalha',
              subtitle: 'Compare um personagem com um monstro',
              icon: Icons.sports_martial_arts,
              route: AppRoutes.battle,
            ),
          ],
        ),
      ),
    );
  }
}
