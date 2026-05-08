import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pokemon_provider.dart';
import '../theme/app_theme.dart';

class DetailScreen extends StatefulWidget {
  final String nameOrId;

  const DetailScreen({super.key, required this.nameOrId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  void initState() {
    super.initState();
    // Carga el detalle al abrir la pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PokemonProvider>().loadDetail(widget.nameOrId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PokemonProvider>(
      builder: (context, provider, _) {
        final pokemon = provider.selectedPokemon;
        final mainColor = pokemon != null && pokemon.types.isNotEmpty
            ? getTypeColor(pokemon.types.first)
            : AppTheme.primary;

        return Scaffold(
          body: provider.isLoadingDetail
              ? const Center(child: CircularProgressIndicator())
              : pokemon == null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline,
                              color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          const Text('No se encontró el pokémon',
                              style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Volver'),
                          ),
                        ],
                      ),
                    )
                  : CustomScrollView(
                      slivers: [
                        // ── SliverAppBar con Hero ──
                        SliverAppBar(
                          expandedHeight: 300,
                          pinned: true,
                          backgroundColor: mainColor.withOpacity(0.85),
                          flexibleSpace: FlexibleSpaceBar(
                            title: Text(
                              _capitalize(pokemon.name),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(blurRadius: 6, color: Colors.black38)
                                ],
                              ),
                            ),
                            background: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    mainColor,
                                    AppTheme.background,
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Hero(
                                  tag: 'pokemon-${pokemon.id}',
                                  child: Image.network(
                                    pokemon.imageUrl,
                                    height: 220,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.catching_pokemon,
                                      size: 100,
                                      color: Colors.white30,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // ── Contenido detalle ──
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Número + tipos
                                Row(
                                  children: [
                                    Text(
                                      '#${pokemon.id.toString().padLeft(3, '0')}',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Spacer(),
                                    ...pokemon.types.map(
                                      (t) => _TypeBadge(type: t),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 24),

                                // Info básica
                                _InfoRow(
                                  icon: Icons.height,
                                  label: 'Altura',
                                  value:
                                      '${(pokemon.height / 10).toStringAsFixed(1)} m',
                                ),
                                _InfoRow(
                                  icon: Icons.monitor_weight_outlined,
                                  label: 'Peso',
                                  value:
                                      '${(pokemon.weight / 10).toStringAsFixed(1)} kg',
                                ),
                                _InfoRow(
                                  icon: Icons.star_outline,
                                  label: 'Exp base',
                                  value: '${pokemon.baseExperience}',
                                ),

                                const SizedBox(height: 8),

                                // Habilidades
                                Text(
                                  'Habilidades',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge,
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: pokemon.abilities
                                      .map((a) => Chip(
                                            label: Text(
                                              _capitalize(a),
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12),
                                            ),
                                            backgroundColor:
                                                Colors.white12,
                                          ))
                                      .toList(),
                                ),

                                const SizedBox(height: 24),

                                // Stats
                                Text(
                                  'Estadísticas base',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge,
                                ),
                                const SizedBox(height: 12),
                                ...pokemon.stats.map(
                                  (stat) => _StatBar(
                                    stat: stat.name,
                                    value: stat.baseStat,
                                    color: mainColor,
                                  ),
                                ),

                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
        );
      },
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

// ── Widgets internos ──

class _TypeBadge extends StatelessWidget {
  final String type;
  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: getTypeColor(type),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _capitalize(type),
        style: const TextStyle(
            color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.white54, size: 20),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
          const Spacer(),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _StatBar extends StatelessWidget {
  final String stat;
  final int value;
  final Color color;
  static const int _maxStat = 255;

  const _StatBar(
      {required this.stat, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              _formatStatName(stat),
              style:
                  const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text(
              '$value',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / _maxStat,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatStatName(String name) {
    const names = {
      'hp': 'HP',
      'attack': 'Ataque',
      'defense': 'Defensa',
      'special-attack': 'Atq. Especial',
      'special-defense': 'Def. Especial',
      'speed': 'Velocidad',
    };
    return names[name] ?? name;
  }
}