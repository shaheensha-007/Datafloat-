import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../Model/Listing_Model.dart';

class ListingService {
  Future<List<Listing>> fetchListings() async {
    try {
      // 1. Load the JSON string from assets
      const assetPath = 'assets/listings.json';
      final String response = await rootBundle.loadString(assetPath);

      // 2. Parse the JSON string into a Dart map
      final data = await json.decode(response) as Map<String, dynamic>;

      // 3. Convert the map into our ListingResponse model
      final listingResponse = ListingResponse.fromJson(data);

      return listingResponse.data;
    } catch (e) {
      print('Error loading listings: $e');
      // Re-throw a specific exception for error handling in the UI
      throw Exception('Failed to load listings data');
    }
  }
}