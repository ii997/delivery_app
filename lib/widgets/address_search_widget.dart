import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../services/google_places_service.dart';
import '../models/delivery_request.dart';
import '../constants/app_colors.dart';
import '../widgets/custom_text_field.dart';

class AddressSearchWidget extends StatefulWidget {
  final String labelText;
  final String hintText;
  final DeliveryAddress? initialAddress;
  final Function(DeliveryAddress) onAddressSelected;
  final bool showCurrentLocationButton;

  const AddressSearchWidget({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.onAddressSelected,
    this.initialAddress,
    this.showCurrentLocationButton = true,
  });

  @override
  State<AddressSearchWidget> createState() => _AddressSearchWidgetState();
}

class _AddressSearchWidgetState extends State<AddressSearchWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<PlaceResult> _searchResults = [];
  bool _isSearching = false;
  bool _showResults = false;
  String _sessionToken = '';

  @override
  void initState() {
    super.initState();
    _sessionToken = DateTime.now().millisecondsSinceEpoch.toString();
    
    if (widget.initialAddress != null) {
      _controller.text = widget.initialAddress!.fullAddress;
    }

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _hideResults();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _hideResults() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() {
          _showResults = false;
        });
      }
    });
  }

  Future<void> _searchPlaces(String query) async {
    if (query.length < 3) {
      setState(() {
        _searchResults.clear();
        _showResults = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final locationProvider = Provider.of<LocationProvider>(context, listen: false);
      final results = await GooglePlacesService.searchPlaces(
        query,
        location: locationProvider.currentPosition != null 
            ? locationProvider.currentLatLng 
            : null,
        sessionToken: _sessionToken,
      );

      if (mounted) {
        setState(() {
          _searchResults = results;
          _showResults = true;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _showResults = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error searching addresses: $e'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _selectPlace(PlaceResult place) async {
    setState(() {
      _isSearching = true;
      _showResults = false;
    });

    try {
      final placeDetails = await GooglePlacesService.getPlaceDetails(
        place.placeId,
        sessionToken: _sessionToken,
      );

      final address = placeDetails.toDeliveryAddress();
      
      setState(() {
        _controller.text = address.fullAddress;
      });

      widget.onAddressSelected(address);
      
      // Generate new session token for next search
      _sessionToken = DateTime.now().millisecondsSinceEpoch.toString();
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error getting place details: $e'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _useCurrentLocation() async {
    final locationProvider = Provider.of<LocationProvider>(context, listen: false);
    
    if (locationProvider.currentPosition == null) {
      await locationProvider.getCurrentLocation();
    }

    if (locationProvider.currentPosition != null) {
      setState(() {
        _isSearching = true;
      });

      try {
        final address = await GooglePlacesService.reverseGeocode(
          locationProvider.currentLatLng,
        );

        setState(() {
          _controller.text = address.fullAddress;
        });

        widget.onAddressSelected(address);
        
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error getting current location address: $e'),
              backgroundColor: AppColors.errorColor,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSearching = false;
          });
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to get current location'),
          backgroundColor: AppColors.warningColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search Field
        CustomTextField(
          controller: _controller,
          focusNode: _focusNode,
          labelText: widget.labelText,
          hintText: widget.hintText,
          prefixIcon: Icons.location_on,
          suffixIcon: _isSearching
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _searchResults.clear();
                      _showResults = false;
                    });
                  },
                ),
          onChanged: _searchPlaces,
          onTap: () {
            if (_searchResults.isNotEmpty) {
              setState(() {
                _showResults = true;
              });
            }
          },
        ),

        // Current Location Button
        if (widget.showCurrentLocationButton) ...[
          const SizedBox(height: 8),
          InkWell(
            onTap: _useCurrentLocation,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.my_location,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Use current location',
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (_isSearching)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
            ),
          ),
        ],

        // Search Results
        if (_showResults && _searchResults.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.borderColor),
              borderRadius: BorderRadius.circular(8),
              color: AppColors.backgroundColor,
            ),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: _searchResults.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final place = _searchResults[index];
                return ListTile(
                  leading: const Icon(
                    Icons.location_on,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                  title: Text(
                    place.mainText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: place.secondaryText.isNotEmpty
                      ? Text(
                          place.secondaryText,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        )
                      : null,
                  onTap: () => _selectPlace(place),
                  dense: true,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

// Simple address display widget
class AddressDisplayWidget extends StatelessWidget {
  final DeliveryAddress address;
  final VoidCallback? onEdit;
  final bool showEditButton;

  const AddressDisplayWidget({
    super.key,
    required this.address,
    this.onEdit,
    this.showEditButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.borderColor),
        borderRadius: BorderRadius.circular(8),
        color: AppColors.surfaceColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on,
                color: AppColors.primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Selected Address',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              if (showEditButton && onEdit != null)
                IconButton(
                  icon: const Icon(
                    Icons.edit,
                    size: 18,
                  ),
                  onPressed: onEdit,
                  style: IconButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(32, 32),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            address.fullAddress,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          if (address.landmark != null) ...[
            const SizedBox(height: 4),
            Text(
              'Near ${address.landmark}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}