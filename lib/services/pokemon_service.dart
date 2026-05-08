import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/models.dart';

class PokemonService {
  static const String _baseUrl = 'https://pokeapi.co/api/v2';
  static const int _pageSize = 20;

  // Trae una página de la lista
  Future<List<Pokemon>> getPokemons({int offset = 0}) async {
    final uri = Uri.parse(
      '$_baseUrl/pokemon?limit=$_pageSize&offset=$offset',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Error al cargar pokémons: ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final results = body['results'] as List;

    return results.map((item) => Pokemon.fromJson(item)).toList();
  }

  // Trae el detalle de un Pokémon por nombre o id
  Future<PokemonDetail> getPokemonDetail(String nameOrId) async {
    final uri = Uri.parse('$_baseUrl/pokemon/$nameOrId');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('No se encontró el pokémon: $nameOrId');
    }

    return PokemonDetail.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  // Búsqueda directa por nombre
  Future<PokemonDetail> searchPokemon(String query) async {
    return getPokemonDetail(query.toLowerCase().trim());
  }
}