import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../widgets/custom_icon_widget.dart';

class LocationSearchBottomSheet extends StatefulWidget {
  final VoidCallback onUseCurrentLocation;
  final Function(String) onLocationSelected;

  const LocationSearchBottomSheet({
    super.key,
    required this.onUseCurrentLocation,
    required this.onLocationSelected,
  });

  @override
  State<LocationSearchBottomSheet> createState() =>
      _LocationSearchBottomSheetState();
}

class _LocationSearchBottomSheetState extends State<LocationSearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.isNotEmpty) {
        _searchAddress(query);
      } else {
        setState(() {
          _searchResults = [];
        });
      }
    });
  }

  Future<void> _searchAddress(String query) async {
    setState(() => _isSearching = true);
    try {
      final url = Uri.parse(
          'https://nominatim.openstreetmap.org/search?q=$query&format=json&addressdetails=1&limit=5');

      final response = await http.get(url, headers: {
        'User-Agent': 'FoodieExpressApp/1.0',
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _searchResults = data;
          _isSearching = false;
        });
      } else {
        setState(() => _isSearching = false);
      }
    } catch (e) {
      setState(() => _isSearching = false);
      debugPrint('Error searching address: $e');
    }
  }

  String _formatAddress(dynamic result) {
    final address = result['address'];
    String part1 =
        address['suburb'] ?? address['neighbourhood'] ?? address['road'] ?? '';
    String part2 = address['city'] ??
        address['town'] ??
        address['village'] ??
        address['county'] ??
        '';

    if (part1.isEmpty && part2.isNotEmpty) {
      part1 = part2;
      part2 = address['state'] ?? '';
    } else if (part1.isNotEmpty && part2.isEmpty) {
      part2 = address['state'] ?? '';
    }

    String displayLocation = '$part1, $part2';
    if (displayLocation.trim() == ',' || displayLocation.trim().isEmpty) {
      displayLocation = result['display_name'].split(',').take(2).join(',');
    }
    return displayLocation;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Location',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search for area, street name...',
              prefixIcon:
                  Icon(Icons.search, color: theme.colorScheme.onSurfaceVariant),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: CustomIconWidget(
              iconName: 'my_location',
              color: theme.colorScheme.primary,
              size: 24,
            ),
            title: const Text('Use current location'),
            onTap: widget.onUseCurrentLocation,
          ),
          const Divider(),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                    ? _searchController.text.isNotEmpty
                        ? Center(
                            child: Text('No results found',
                                style: theme.textTheme.bodyMedium))
                        : const SizedBox.shrink()
                    : ListView.builder(
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final result = _searchResults[index];
                          final formattedAddress = _formatAddress(result);
                          return ListTile(
                            leading: Icon(Icons.location_on_outlined,
                                color: theme.colorScheme.onSurfaceVariant),
                            title: Text(formattedAddress),
                            subtitle: Text(
                              result['display_name'],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                            onTap: () =>
                                widget.onLocationSelected(formattedAddress),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
