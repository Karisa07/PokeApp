import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pokemon_provider.dart';
import '../widgets/widgets.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 300) {
      context.read<PokemonProvider>().loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _goToDetail(BuildContext context, String nameOrId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(nameOrId: nameOrId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // ── SliverAppBar (igual patrón que Spotiapp) ──
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'PokeApp',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFAE800), Color(0xFF4D85EF)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Opacity(
                    opacity: 0.15,
                    child: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/5/53/Pok%C3%A9_Ball_icon.svg',
                      width: 180,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(_showSearch ? Icons.close : Icons.search),
                onPressed: () {
                  setState(() => _showSearch = !_showSearch);
                  if (!_showSearch) {
                    _searchController.clear();
                    context.read<PokemonProvider>().clearSearch();
                  }
                },
              ),
            ],
          ),

          // ── Barra de búsqueda (colapsable) ──
          if (_showSearch)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Buscar pokémon (ej: charizard)',
                    hintStyle: const TextStyle(color: Colors.white54),
                    prefixIcon:
                        const Icon(Icons.search, color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (query) =>
                      context.read<PokemonProvider>().search(query),
                ),
              ),
            ),

          // ── Contenido principal ──
          Consumer<PokemonProvider>(
            builder: (context, provider, _) {
              // Error
              if (provider.errorMessage != null && provider.pokemons.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            color: Colors.red, size: 48),
                        const SizedBox(height: 12),
                        Text(provider.errorMessage!,
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: provider.loadPokemons,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              // Cargando inicial
              if (provider.isLoading) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              // Resultados de búsqueda
              if (_showSearch) {
                if (provider.isSearching) {
                  return const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (provider.searchResults.isEmpty &&
                    _searchController.text.isNotEmpty) {
                  return const SliverFillRemaining(
                    child: Center(
                      child: Text('No se encontró ningún pokémon',
                          style: TextStyle(color: Colors.white70)),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      final p = provider.searchResults[i];
                      return ListTile(
                        leading: Image.network(p.imageUrl,
                            width: 50, height: 50, fit: BoxFit.contain),
                        title: Text(
                          _capitalize(p.name),
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          p.types.join(' / '),
                          style: const TextStyle(color: Colors.white54),
                        ),
                        onTap: () => _goToDetail(context, p.name),
                      );
                    },
                    childCount: provider.searchResults.length,
                  ),
                );
              }

              // Grid principal
              return SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, index) {
                      // Indicador de carga al final
                      if (index == provider.pokemons.length) {
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      }
                      final pokemon = provider.pokemons[index];
                      return PokemonCard(
                        pokemon: pokemon,
                        onTap: () => _goToDetail(context, pokemon.name),
                      );
                    },
                    childCount: provider.pokemons.length +
                        (provider.isLoadingMore ? 1 : 0),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}