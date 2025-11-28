import 'package:flutter/material.dart';
import '../models/restoran_model.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

class RestoranController extends ChangeNotifier {
  final ApiService _api = ApiService();
  final DatabaseHelper _db = DatabaseHelper();

  List<Restaurant> _allRestaurants = []; 
  
  List<Restaurant> restaurants = [];
  
  List<Restaurant> favorites = [];
  
  bool isLoading = false;

  Future<void> fetchList() async {
    isLoading = true;
    notifyListeners();
    try {
      _allRestaurants = await _api.getList();
      restaurants = List.from(_allRestaurants); 
    } catch (e) {
      debugPrint('Error fetchList: $e');
    }
    isLoading = false;
    notifyListeners();
  }

  void searchLocal(String query) {
    if (query.isEmpty) {
      restaurants = List.from(_allRestaurants); 
    } else {
      restaurants = _allRestaurants.where((resto) {
        final nameLower = resto.name.toLowerCase();
        final cityLower = resto.city.toLowerCase();
        final searchLower = query.toLowerCase();

        return nameLower.contains(searchLower) || cityLower.contains(searchLower);
      }).toList();
    }
    notifyListeners();
  }

  Future<void> searchApi(String query) async {
    isLoading = true;
    notifyListeners();
    try {
      if (query.isEmpty || query == 'Semua') {
        await fetchList();
      } else {
        final result = await _api.search(query);
        restaurants = result;
      }
    } catch (e) {
      debugPrint('Error searchApi: $e');
    }
    isLoading = false;
    notifyListeners();
  }

  void sortRestaurants(String criterion, bool ascending) {
    if (criterion == 'name') {
      restaurants.sort((a, b) {
        if (ascending) {
          return a.name.toLowerCase().compareTo(b.name.toLowerCase()); 
        } else {
          return b.name.toLowerCase().compareTo(a.name.toLowerCase()); 
        }
      });
    } else if (criterion == 'rating') {
      restaurants.sort((a, b) {
        if (ascending) {
          return a.rating.compareTo(b.rating); 
        } else {
          return b.rating.compareTo(a.rating); 
        }
      });
    }
    notifyListeners();
  }

  Future<void> loadFavorites() async {
    favorites = await _db.getFavs();
    notifyListeners();
  }

  Future<void> toggleFavorite(Restaurant r) async {
    if (await _db.isFav(r.id)) {
      await _db.removeFav(r.id);
    } else {
      await _db.insertFav(r);
    }
    await loadFavorites();
  }

  Future<bool> isFavorite(String id) async => await _db.isFav(id);

  Future<List<CustomerReview>?> addReview(String id, String name, String review) async {
    try {
      return await _api.postReview(id, name, review);
    } catch (e) {
      debugPrint('Error addReview: $e');
      return null;
    }
  }
}