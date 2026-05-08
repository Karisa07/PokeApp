import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/pokemon_service.dart';

class PokemonProvider extends ChangeNotifier {
  final PokemonService _service = PokemonService();

  // --- Lista principal ---
  List<Pokemon> pokemons = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  String? errorMessage;
  int _offset = 0;
  bool hasMore = true;

  // --- Detalle ---
  PokemonDetail? selectedPokemon;
  bool isLoadingDetail = false;

  // --- Búsqueda ---
  List<PokemonDetail> searchResults = [];
  bool isSearching = false;

  PokemonProvider() {
    loadPokemons();
  }

  // Carga inicial
  Future<void> loadPokemons() async {
    if (isLoading) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getPokemons(offset: 0);
      pokemons = result;
      _offset = result.length;
      hasMore = result.isNotEmpty;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Paginación (scroll infinito)
  Future<void> loadMore() async {
    if (isLoadingMore || !hasMore) return;
    isLoadingMore = true;
    notifyListeners();

    try {
      final result = await _service.getPokemons(offset: _offset);
      pokemons.addAll(result);
      _offset += result.length;
      hasMore = result.isNotEmpty;
    } catch (_) {
      // silencioso: no se muestra error en paginación
    } finally {
      isLoadingMore = false;
      notifyListeners();
    }
  }

  // Detalle
  Future<void> loadDetail(String nameOrId) async {
    selectedPokemon = null;
    isLoadingDetail = true;
    notifyListeners();

    try {
      selectedPokemon = await _service.getPokemonDetail(nameOrId);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoadingDetail = false;
      notifyListeners();
    }
  }

  // Búsqueda
  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();

    try {
      final result = await _service.searchPokemon(query);
      searchResults = [result];
    } catch (_) {
      searchResults = [];
    } finally {
      isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    searchResults = [];
    notifyListeners();
  }
}