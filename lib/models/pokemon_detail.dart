class PokemonDetail {
  final int id;
  final String name;
  final int height;
  final int weight;
  final int baseExperience;
  final List<String> types;
  final List<PokemonStat> stats;
  final List<String> abilities;
  final String imageUrl;

  const PokemonDetail({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.baseExperience,
    required this.types,
    required this.stats,
    required this.abilities,
    required this.imageUrl,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final types = (json['types'] as List)
        .map((t) => t['type']['name'] as String)
        .toList();

    final stats = (json['stats'] as List)
        .map((s) => PokemonStat.fromJson(s))
        .toList();

    final abilities = (json['abilities'] as List)
        .map((a) => a['ability']['name'] as String)
        .toList();

    final id = json['id'] as int;

    return PokemonDetail(
      id: id,
      name: json['name'] as String,
      height: json['height'] as int,
      weight: json['weight'] as int,
      baseExperience: (json['base_experience'] ?? 0) as int,
      types: types,
      stats: stats,
      abilities: abilities,
      imageUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
    );
  }
}

class PokemonStat {
  final String name;
  final int baseStat;

  const PokemonStat({required this.name, required this.baseStat});

  factory PokemonStat.fromJson(Map<String, dynamic> json) => PokemonStat(
        name: json['stat']['name'] as String,
        baseStat: json['base_stat'] as int,
      );
}