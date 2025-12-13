import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../Model/Listing_Model.dart';

class ListingService {
  Future<List<Listing>> fetchListings() async {
    try {
      const assetPath = 'assets/listings.json';
      final String response = await rootBundle.loadString(assetPath);

      final data = await json.decode(response) as Map<String, dynamic>;

      final listingResponse = ListingResponse.fromJson(data);

      return listingResponse.data;
    } catch (e) {
      print('Error loading listings: $e');
      throw Exception('Failed to load listings data');
    }
  }
}