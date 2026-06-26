import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/app_strings.dart';
import '../../providers/locale_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/constants.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  Position? _currentPosition;
  bool _isLoadingLocation = true;
  String? _locationError;
  String? _selectedPlace;
  final Set<Marker> _markers = {};

  static const _campusCenter = LatLng(
    AppConstants.campusLat,
    AppConstants.campusLng,
  );

  @override
  void initState() {
    super.initState();
    _initMarkers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _requestLocation();
    });
  }

  void _initMarkers() {
    AppConstants.campusPoints.forEach((name, coords) {
      _markers.add(
        Marker(
          markerId: MarkerId(name),
          position: LatLng(coords['lat']!, coords['lng']!),
          infoWindow: InfoWindow(title: name),
          icon: BitmapDescriptor.defaultMarkerWithHue(_markerHue(name)),
          onTap: () => setState(() => _selectedPlace = name),
        ),
      );
    });
  }

  static Color _placeColor(String name) {
    if (name.contains('Амфитеатар')) return Colors.blue;
    if (name.contains('Лаб')) return Colors.green;
    if (name.contains('служба') || name.contains('Деканат')) return Colors.orange;
    if (name.contains('Библиотека')) return Colors.purple;
    if (name.contains('Кафетерија')) return Colors.amber.shade700;
    return AppTheme.primary;
  }

  double _markerHue(String name) {
    if (name.contains('Амфитеатар')) return BitmapDescriptor.hueBlue;
    if (name.contains('Лаб')) return BitmapDescriptor.hueGreen;
    if (name.contains('служба') || name.contains('Деканат')) return BitmapDescriptor.hueOrange;
    if (name.contains('Библиотека')) return BitmapDescriptor.hueViolet;
    if (name.contains('Кафетерија')) return BitmapDescriptor.hueYellow;
    return BitmapDescriptor.hueAzure;
  }

  Future<void> _requestLocation() async {
    if (!mounted) return;
    setState(() { _isLoadingLocation = true; _locationError = null; });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        setState(() { _locationError = AppStrings.of(context).locationDisabled; _isLoadingLocation = false; });
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (!mounted) return;
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
        if (permission == LocationPermission.denied) {
          setState(() { _locationError = AppStrings.of(context).locationDenied; _isLoadingLocation = false; });
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() { _locationError = AppStrings.of(context).locationDeniedForever; _isLoadingLocation = false; });
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (!mounted) return;
      setState(() { _currentPosition = position; _isLoadingLocation = false; });
      _addCurrentLocationMarker(position);
    } catch (e) {
      if (mounted) {
        setState(() { _locationError = AppStrings.of(context).locationErrorMsg; _isLoadingLocation = false; });
      }
    }
  }

  void _addCurrentLocationMarker(Position pos) {
    final s = AppStrings.of(context);
    _markers.removeWhere((m) => m.markerId.value == '_my_location');
    _markers.add(Marker(
      markerId: const MarkerId('_my_location'),
      position: LatLng(pos.latitude, pos.longitude),
      infoWindow: InfoWindow(title: s.myLocation),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
    ));
    setState(() {});
    _mapController?.animateCamera(
      CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
    );
  }

  void _goToPlace(String name) {
    final coords = AppConstants.campusPoints[name]!;
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(coords['lat']!, coords['lng']!), 19),
    );
    setState(() => _selectedPlace = name);
  }

  void _centerOnCampus() {
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_campusCenter, 17),
    );
  }

  Future<void> _navigateToFinki() async {
    final uri = Uri.parse(
        'google.navigation:q=${AppConstants.campusLat},${AppConstants.campusLng}&mode=d');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      final webUri = Uri.parse(
          'https://www.google.com/maps/dir/?api=1&destination=${AppConstants.campusLat},${AppConstants.campusLng}');
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(s.mapTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: s.language,
            onPressed: () => context.read<LocaleProvider>().toggleLocale(),
          ),
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.white),
            onPressed: _currentPosition != null
                ? () => _addCurrentLocationMarker(_currentPosition!)
                : _requestLocation,
            tooltip: s.myLocationTooltip,
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out_map, color: Colors.white),
            onPressed: _centerOnCampus,
            tooltip: s.showCampusTooltip,
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(target: _campusCenter, zoom: 17),
            markers: _markers,
            myLocationEnabled: _currentPosition != null,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            onMapCreated: (controller) => _mapController = controller,
            onTap: (_) => setState(() => _selectedPlace = null),
          ),
          if (_isLoadingLocation)
            Positioned(
              top: 16, left: 16, right: 16,
              child: _buildInfoBanner(
                message: s.locationGetting,
                icon: Icons.location_searching,
                isLoading: true,
              ),
            ),
          if (_locationError != null)
            Positioned(
              top: 16, left: 16, right: 16,
              child: _buildErrorBanner(_locationError!, s),
            ),
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildPlacesList(s),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner({required String message, required IconData icon, bool isLoading = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8)],
      ),
      child: Row(
        children: [
          if (isLoading)
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          else
            Icon(icon, size: 18, color: AppTheme.primary),
          const SizedBox(width: 10),
          Text(message, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildErrorBanner(String message, AppStrings s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_off, size: 18, color: AppTheme.error),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: const TextStyle(fontSize: 12, color: AppTheme.error))),
          TextButton(
            onPressed: _requestLocation,
            child: Text(s.tryAgain),
          ),
        ],
      ),
    );
  }

  Widget _buildPlacesList(AppStrings s) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12, offset: Offset(0, -2))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(s.keyLocations,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton.icon(
              onPressed: _navigateToFinki,
              icon: const Icon(Icons.directions, size: 18),
              label: Text(s.navigateToFinki),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(44),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          SizedBox(
            height: 90,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: AppConstants.campusPoints.keys
                  .map((name) => _PlaceChip(
                        name: name,
                        isSelected: _selectedPlace == name,
                        color: _MapScreenState._placeColor(name),
                        onTap: () => _goToPlace(name),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _PlaceChip extends StatelessWidget {
  final String name;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;

  const _PlaceChip({
    required this.name,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  IconData get _icon {
    if (name.contains('Амфитеатар')) return Icons.theater_comedy_outlined;
    if (name.contains('Лаб')) return Icons.computer_outlined;
    if (name.contains('служба')) return Icons.admin_panel_settings_outlined;
    if (name.contains('Деканат')) return Icons.account_balance_outlined;
    if (name.contains('Библиотека')) return Icons.local_library_outlined;
    if (name.contains('Кафетерија')) return Icons.local_cafe_outlined;
    return Icons.location_on_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 100,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? color : color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color, width: isSelected ? 2 : 1),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_icon, size: 22, color: isSelected ? Colors.white : color),
              const SizedBox(height: 6),
              Text(
                name,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
