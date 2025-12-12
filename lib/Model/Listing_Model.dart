import 'dart:convert';
import 'package:intl/intl.dart'; // Add 'intl: ^0.18.1' to your pubspec.yaml if you don't have it

class Listing {
  final String propertyRT;
  final int cmnCmnKey;
  final String? listAgentName;
  final String? listAgentOffice;
  final List<String> pictures;
  final String idcMlsNumber;
  final int? sqft;
  final int? beds;
  final String? idcRemarks;
  final String idcStatus;
  final double idcListPrice;
  final bool idcDisplayAddress;
  final int mlsPhotoCount;
  final String idcPropertyType;
  final int bathstotal;
  final String idcFullAddress;

  Listing({
    required this.propertyRT,
    required this.cmnCmnKey,
    this.listAgentName,
    this.listAgentOffice,
    required this.pictures,
    required this.idcMlsNumber,
    this.sqft,
    this.beds,
    this.idcRemarks,
    required this.idcStatus,
    required this.idcListPrice,
    required this.idcDisplayAddress,
    required this.mlsPhotoCount,
    required this.idcPropertyType,
    required this.bathstotal,
    required this.idcFullAddress,
  });

  factory Listing.fromJson(Map<String, dynamic> json) {
    return Listing(
      propertyRT: json['PROPERTYRT'] as String,
      cmnCmnKey: json['CMNCMNKEY'] as int,
      listAgentName: json['LISTAGENTNAME'] as String?,
      listAgentOffice: json['LISTAGENTOFFICE'] as String?,
      // Handle potential null or malformed PICTURE array
      pictures: (json['PICTURE'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
          [],
      idcMlsNumber: json['IDCMLSNUMBER'] as String,
      sqft: json['SQFT'] as int?,
      beds: json['BEDS'] as int?,
      idcRemarks: json['IDCREMARKS'] as String?,
      idcStatus: json['IDCSTATUS'] as String,
      // Handle potential number types (int/double) for price conversion
      idcListPrice: (json['IDCLISTPRICE'] as num).toDouble(),
      idcDisplayAddress: json['IDCDISPLAYADDRESS'] as bool? ?? true,
      mlsPhotoCount: json['MLSPHOTOCOUNT'] as int? ?? 0,
      idcPropertyType: json['IDCPROPERTYTYPE'] as String,
      bathstotal: json['BATHSTOTAL'] as int? ?? 0,
      idcFullAddress: json['IDCFULLADDRESS'] as String,
    );
  }

  // Helper method for currency formatting
  String get formattedPrice {
    final formatter = NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 0);
    return formatter.format(idcListPrice);
  }
}

// Top-level model for the entire JSON file structure
class ListingResponse {
  final List<Listing> data;

  ListingResponse({required this.data});

  factory ListingResponse.fromJson(Map<String, dynamic> json) {
    return ListingResponse(
      data: (json['data'] as List<dynamic>)
          .map((e) => Listing.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}