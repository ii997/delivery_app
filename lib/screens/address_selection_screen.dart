import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../widgets/address_search_widget.dart';
import '../widgets/map_address_picker.dart';
import '../models/address_model.dart';
import '../models/delivery_request.dart';

class AddressSelectionScreen extends StatefulWidget {
  final String title;
  final AddressModel? initialAddress;
  final Function(AddressModel) onAddressSelected;

  const AddressSelectionScreen({
    super.key,
    required this.title,
    required this.onAddressSelected,
    this.initialAddress,
  });

  @override
  State<AddressSelectionScreen> createState() => _AddressSelectionScreenState();
}

class _AddressSelectionScreenState extends State<AddressSelectionScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  AddressModel? _selectedAddress;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _selectedAddress = widget.initialAddress;
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onAddressSelected(AddressModel address) {
    setState(() {
      _selectedAddress = address;
    });
    widget.onAddressSelected(address);
    Navigator.of(context).pop();
  }

  void _onDeliveryAddressSelected(DeliveryAddress deliveryAddress) {
    // Convert DeliveryAddress to AddressModel
    final addressModel = AddressModel(
      id: '${deliveryAddress.latitude}_${deliveryAddress.longitude}',
      address: deliveryAddress.fullAddress,
      latitude: deliveryAddress.latitude,
      longitude: deliveryAddress.longitude,
      city: _extractCityFromAddress(deliveryAddress.fullAddress),
      state: 'Metro Manila', // Default for Philippines
      postalCode: _extractPostalCodeFromAddress(deliveryAddress.fullAddress),
    );
    _onAddressSelected(addressModel);
  }

  DeliveryAddress? _convertToDeliveryAddress(AddressModel? addressModel) {
    if (addressModel == null) return null;
    return DeliveryAddress(
      fullAddress: addressModel.address,
      latitude: addressModel.latitude,
      longitude: addressModel.longitude,
      landmark: addressModel.city.isNotEmpty ? addressModel.city : null,
    );
  }

  String _extractCityFromAddress(String address) {
    final parts = address.split(',');
    if (parts.length >= 2) {
      final cityPart = parts[parts.length - 2].trim();
      return cityPart.isNotEmpty ? cityPart : 'Unknown';
    }
    return 'Unknown';
  }

  String _extractPostalCodeFromAddress(String address) {
    final postalRegex = RegExp(r'\b\d{4}\b');
    final match = postalRegex.firstMatch(address);
    return match?.group(0) ?? '';
  }

  void _openMapPicker() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MapAddressPicker(
          title: widget.title,
          initialLocation: _selectedAddress != null
              ? LatLng(_selectedAddress!.latitude, _selectedAddress!.longitude)
              : null,
          onAddressSelected: _onAddressSelected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(
              icon: Icon(Icons.search),
              text: 'Search',
            ),
            Tab(
              icon: Icon(Icons.map),
              text: 'Map',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Search Tab
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Search for an address',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                AddressSearchWidget(
                  labelText: 'Search Address',
                  hintText: 'Enter address, landmark, or place name',
                  onAddressSelected: _onDeliveryAddressSelected,
                  initialAddress: _convertToDeliveryAddress(_selectedAddress),
                ),
                const SizedBox(height: 24),
                
                // Recent addresses section
                Text(
                  'Recent Addresses',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      _buildRecentAddressItem(
                        context,
                        'Work',
                        'Makati Business District, Makati City',
                        Icons.work,
                      ),
                      _buildRecentAddressItem(
                        context,
                        'Home',
                        'Bonifacio Global City, Taguig',
                        Icons.home,
                      ),
                      _buildRecentAddressItem(
                        context,
                        'Mall of Asia',
                        'SM Mall of Asia, Pasay City',
                        Icons.shopping_bag,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Map Tab
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue[600],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tap "Open Map" to select location on map',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              
              if (_selectedAddress != null) ...[
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Selected Address:',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _selectedAddress!.address,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _openMapPicker,
                    icon: const Icon(Icons.map),
                    label: const Text('Open Map Selector'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Quick location buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Locations',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickLocationButton(
                            context,
                            'Current Location',
                            Icons.my_location,
                            () {
                              // This would use current location
                              _openMapPicker();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickLocationButton(
                            context,
                            'Pin on Map',
                            Icons.add_location,
                            _openMapPicker,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAddressItem(
    BuildContext context,
    String title,
    String address,
    IconData icon,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.grey[200],
        child: Icon(icon, color: Colors.grey[600]),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(address),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () {
        // This would normally load from saved addresses
        final dummyAddress = AddressModel(
          id: '',
          address: address,
          latitude: 14.5995,
          longitude: 120.9842,
          city: 'Manila',
          state: 'Metro Manila',
          postalCode: '1000',
        );
        _onAddressSelected(dummyAddress);
      },
    );
  }

  Widget _buildQuickLocationButton(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      ),
    );
  }
}