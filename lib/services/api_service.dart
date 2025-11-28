import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/restoran_model.dart';

class ApiService {
  static const String _baseUrl = 'https://restaurant-api.dicoding.dev';

  String getImageUrl(String pictureId) => '$_baseUrl/images/medium/$pictureId';

  Future<List<Restaurant>> getList() async {
    final response = await http.get(Uri.parse('$_baseUrl/list'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['restaurants'] as List).map((e) => Restaurant.fromJson(e)).toList();
    }
    throw Exception('Gagal load list');
  }

  Future<List<Restaurant>> search(String query) async {
    final response = await http.get(Uri.parse('$_baseUrl/search?q=$query'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return (data['restaurants'] as List).map((e) => Restaurant.fromJson(e)).toList();
    }
    throw Exception('Gagal search');
  }

  Future<RestaurantDetail> getDetail(String id) async {
    final response = await http.get(Uri.parse('$_baseUrl/detail/$id'));
    if (response.statusCode == 200) {
      return RestaurantDetail.fromJson(json.decode(response.body));
    }
    throw Exception('Gagal load detail');
  }

  Future<List<CustomerReview>> postReview(String id, String name, String review) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/review'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'id': id, 'name': name, 'review': review}),
    );

    final data = json.decode(response.body);
    
    if (data['error'] == false) {
      return (data['customerReviews'] as List)
          .map((e) => CustomerReview.fromJson(e))
          .toList();
    } else {
      throw Exception('Gagal kirim review');
    }
  }
}