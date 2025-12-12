import 'package:datafloat/services/ApiServies.dart';
import 'package:datafloat/view/detaliscards.dart';
import 'package:flutter/material.dart';
import 'package:datafloat/Model/Listing_Model.dart' as MyModel;


class ListPage extends StatefulWidget {
  const ListPage({super.key});

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  final ListingService _service = ListingService();
  final TextEditingController _searchController = TextEditingController();

  List<MyModel.Listing> _allListings = [];
  List<MyModel.Listing> _filteredListings = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchListings();
    _searchController.addListener(_filterListings);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchListings() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final listings = await _service.fetchListings();
      setState(() {
        _allListings = listings;
        _filteredListings = listings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load data. ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  void _filterListings() {
    final query = _searchController.text.toLowerCase();

    final filtered = _allListings.where((listing) {
      return listing.idcFullAddress.toLowerCase().contains(query);
    }).toList();

    setState(() {
      _filteredListings = filtered;
    });
  }

  void _navigateToDetail(MyModel.Listing listing) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(listing: listing),
      ),
    );
  }


  Widget _buildSearchBarForAppBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.35),
        borderRadius: BorderRadius.circular(10.0),
      ),
      height: 40,
      child: Center(
        child: TextField(
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
            hintText: 'Wheeler, MI',
            hintStyle: TextStyle(color: Colors.white70),
            prefixIcon: const Icon(Icons.search, color: Colors.white),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => setState(() {
                _searchController.clear();
                _filterListings();
              }),
            )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildListingItem(MyModel.Listing listing) {
    return InkWell(
      onTap: () => _navigateToDetail(listing),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE0E0E0))),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Image.network(
                listing.pictures.isNotEmpty ? listing.pictures.first : 'https://via.placeholder.com/100',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        listing.formattedPrice,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          listing.idcStatus,
                          style: TextStyle(
                            color: Colors.blue[800],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    listing.idcFullAddress,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (listing.beds != null && listing.beds! > 0)
                        _buildIconText(Icons.bed, listing.beds.toString()),
                      if (listing.bathstotal > 0)
                        _buildIconText(Icons.bathroom, listing.bathstotal.toString()),
                      if (listing.sqft != null && listing.sqft! > 0)
                        _buildIconText(Icons.square_foot, '${listing.sqft} Sqft'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconText(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue),
          const SizedBox(width: 4),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildFloatingResultBar() {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.75),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Text(
        '${_filteredListings.length.toString().padLeft(2, '0')} listings found',
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget bodyContent;

    if (_isLoading) {
      bodyContent = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      bodyContent = Center(child: Text(_error!));
    } else if (_filteredListings.isEmpty && _searchController.text.isNotEmpty) {
      bodyContent = const Center(child: Text('No listings found for this address.'));
    } else if (_filteredListings.isEmpty) {
      bodyContent = const Center(child: Text('No listings available.'));
    } else {
      bodyContent = ListView.builder(
        itemCount: _filteredListings.length,
        itemBuilder: (context, index) {
          final listing = _filteredListings[index];
          return _buildListingItem(listing);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue[600],
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: _buildSearchBarForAppBar(),
        automaticallyImplyLeading: true,
      ),
      body: Column(
        children: [
          SizedBox(
            height: 30,
          ),
          Expanded(
            child: bodyContent,
          ),
          if (_searchController.text.isNotEmpty && !_isLoading && _error == null)
            _buildFloatingResultBar(),
        ],
      ),
    );
  }
}