import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/quote_model.dart';

class ApiService {
  static const String _url = 'https://zenquotes.io/api/quotes';

  Future<List<Quote>> fetchQuotes() async {
    try {
      final response = await http.get(Uri.parse(_url));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Quote.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar datos: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching quotes: $e');
      return [];
    }
  }
}