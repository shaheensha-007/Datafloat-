// lib/screens/detail_page.dart

import 'package:flutter/material.dart';
import '../Model/Listing_Model.dart';

class DetailPage extends StatefulWidget {
  final Listing listing;

  const DetailPage({super.key, required this.listing});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Image Gallery Implementation (Updated to fix MLS# positioning)
  Widget _buildImageGallery(BuildContext context) {
    final imageCount = widget.listing.pictures.length;

    return SliverAppBar(
      expandedHeight: 300.0,
      floating: false,
      pinned: true,
      backgroundColor: Colors.white,
      leading: CircleAvatar(
        backgroundColor: const Color(0xffF4F4F4),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        CircleAvatar(
          backgroundColor: const Color(0xffF4F4F4),
          child: IconButton(
            icon: const Icon(Icons.share, color: Colors.black),
            onPressed: () {},
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Image Carousel for the Gallery
            imageCount > 0
                ? PageView.builder(
              controller: _pageController,
              itemCount: imageCount,
              itemBuilder: (context, index) {
                return Image.network(
                  widget.listing.pictures[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.grey[300],
                    child: const Center(child: Icon(Icons.broken_image, size: 50, color: Colors.grey)),
                  ),
                );
              },
            )
                : Container(
              color: Colors.grey[300],
              child: const Center(child: Text('No Images Available')),
            ),

            // MLS# Tag (Positioned within the Stack for correct overlay)
            // Positioned to the right of the back button and left of the share button
            Positioned(
              top: 10.0,
              left: 72.0, // Adjusted to clear the leading button
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text('MLS# ${widget.listing.idcMlsNumber}',
                    style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)
                ),
              ),
            ),

            // Image Counter Overlay
            if (imageCount > 0)
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${_currentPage + 1}/$imageCount',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceAndStatus() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.listing.formattedPrice,
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
              ),
              // Moved Property Type next to Price for better layout
              Text(
                widget.listing.idcPropertyType,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: widget.listing.idcStatus == 'Active' ? Colors.blue[100] : Colors.orange[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.listing.idcStatus,
                  style: TextStyle(
                    color: widget.listing.idcStatus == 'Active' ? Colors.blue[800] : Colors.orange[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildAddress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Text(
        widget.listing.idcFullAddress,
        style: const TextStyle(fontSize: 18, color: Colors.black87),
      ),
    );
  }

  Widget _buildKeyInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _buildDetailIcon(Icons.bed, widget.listing.beds),
          _buildDetailIcon(Icons.bathroom, widget.listing.bathstotal),
          _buildDetailIcon(Icons.square_foot, widget.listing.sqft, suffix: 'Sqft'),
        ],
      ),
    );
  }

  Widget _buildDetailIcon(IconData icon, int? count, {String? suffix}) {
    if (count == null || count == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(right: 24.0),
      child: Row(
        children: [
          Icon(icon, size: 24, color: Colors.blue),
          const SizedBox(width: 4),
          Text(
            '${count}${suffix != null ? ' $suffix' : ''}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildLinks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          _buildLinkButton(Icons.language, 'View on website'),
          const SizedBox(width: 24),
          _buildLinkButton(Icons.location_on, 'View on map'),
        ],
      ),
    );
  }

  Widget _buildLinkButton(IconData icon, String text) {
    return TextButton.icon(
      icon: Icon(icon, color: Colors.blue),
      label: Text(text, style: const TextStyle(color: Colors.blue)),
      onPressed: () {
        // Implement launch URL/map functionality here
      },
    );
  }

  // FIXED: TabBarView children should be scrollable if their content might overflow
  Widget _buildTabView() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'Details'),
              Tab(text: 'Listing Agent'),
            ],
          ),
          // Use Flexible to let the TabBarView take the remaining space
          // This requires the parent Column to have constrained height, which is
          // not the case inside a SliverList, hence we keep the fixed height
          // but ensure the tab content is scrollable.
          SizedBox(
            height: 350, // Slightly increased height for padding/margins
            child: TabBarView(
              children: [
                _buildDetailsTab(),
                _buildAgentTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FIXED: Wrapped the details content in a single-child scroll view (ListView/SingleChildScrollView)
  Widget _buildDetailsTab() {
    // This allows the Remarks text to be arbitrarily long without causing overflow
    // inside the fixed-height TabBarView SizedBox.
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('MLS#', widget.listing.idcMlsNumber),
            _buildDetailRow('Property Type', widget.listing.idcPropertyType),
            _buildDetailRow('Status', widget.listing.idcStatus),
            const Divider(),
            if (widget.listing.idcRemarks != null)
              Text(widget.listing.idcRemarks!),
          ],
        ),
      ),
    );
  }

  // FIXED: Wrapped the agent content in a single-child scroll view
  Widget _buildAgentTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Name', widget.listing.listAgentName ?? 'N/A'),
            _buildDetailRow('Office', widget.listing.listAgentOffice ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.black87)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildImageGallery(context),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                _buildPriceAndStatus(),
                _buildAddress(),
                _buildKeyInfo(),
                _buildLinks(),
                _buildTabView(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}