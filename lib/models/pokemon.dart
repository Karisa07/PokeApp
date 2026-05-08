class Pokemon {
  final String name;
  final String url;

  // ID extraído de la URL: .../pokemon/25/
  int get id {
    final segments = url.split('/')..removeWhere((s) => s.isEmpty);
    return int.tryParse(segments.last) ?? 0;
  }

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png';

  const Pokemon({required this.name, required this.url});

  factory Pokemon.fromJson(Map<String, dynamic> json) => Pokemon(
        name: json['name'] as String,
        url: json['url'] as String,
      );
}