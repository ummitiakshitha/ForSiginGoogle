import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../core/constants.dart';
import '../providers/location_provider.dart';
import '../providers/campus_places_provider.dart';
import '../widgets/place_card.dart';
import '../models/campus_place.dart';
import '../utils/ui_utils.dart';
import '../providers/auth_provider.dart' as auth;

/// ──────────────────────────────────────────────
///  FIND ME SCREEN — Map + Nearby Places
/// ──────────────────────────────────────────────

class FindMeScreen extends StatefulWidget {
  const FindMeScreen({super.key});

  @override
  State<FindMeScreen> createState() => _FindMeScreenState();
}

class _FindMeScreenState extends State<FindMeScreen> {
  GoogleMapController? _mapCtrl;

  Widget _buildMap(LocationProvider locProvider, Set<Marker> markers) {
    final userLat = locProvider.lat;
    final userLng = locProvider.lng;

    if (locProvider.currentPosition == null) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppConstants.primaryGreen),
            SizedBox(height: 12),
            Text('Getting your location…'),
          ],
        ),
      );
    }

    // Google Maps works on Android/iOS and web (with API key in index.html).
    // On unsupported platforms, show a placeholder instead of crashing.
    try {
      return GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(userLat, userLng),
          zoom: 17,
        ),
        markers: markers,
        myLocationEnabled: !kIsWeb, // web already shows user marker
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        onMapCreated: (ctrl) => _mapCtrl = ctrl,
      );
    } catch (_) {
      return _MapPlaceholder(lat: userLat, lng: userLng);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locProvider = context.watch<LocationProvider>();
    final placesProvider = context.watch<CampusPlacesProvider>();

    final userLat = locProvider.lat;
    final userLng = locProvider.lng;
    final places = placesProvider.places;

    // Sort places by distance
    final sortedPlaces = List<CampusPlace>.from(places);
    sortedPlaces.sort((a, b) {
      final da = locProvider.distanceTo(a.latitude, a.longitude);
      final db = locProvider.distanceTo(b.latitude, b.longitude);
      return da.compareTo(db);
    });
    final nearest3 = sortedPlaces.take(3).toList();

    // Build markers
    final markers = <Marker>{};
    if (locProvider.currentPosition != null) {
      markers.add(Marker(
        markerId: const MarkerId('user'),
        position: LatLng(userLat, userLng),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'You are here'),
      ));
    }
    for (final p in places) {
      markers.add(Marker(
        markerId: MarkerId(p.id),
        position: LatLng(p.latitude, p.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        infoWindow: InfoWindow(title: p.name, snippet: p.type),
      ));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Me'),
        leading: IconButton(
          icon: const Icon(Icons.logout_rounded),
          onPressed: () => UIUtils.showLogoutConfirmation(
            context,
            context.read<auth.AuthProvider>(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: () {
              if (locProvider.currentPosition != null) {
                _mapCtrl?.animateCamera(
                  CameraUpdate.newLatLng(LatLng(userLat, userLng)),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Map
          Expanded(
            flex: 3,
            child: _buildMap(locProvider, markers),
          ),

          // Nearest places cards
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
                    child: Text(
                      'Nearest Places',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: nearest3.isEmpty
                        ? Center(
                            child: Text(
                              'No campus places found.\nAdd them in Firestore.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(bottom: 8),
                            itemCount: nearest3.length,
                            itemBuilder: (_, i) {
                              final p = nearest3[i];
                              final dist = locProvider.distanceTo(
                                  p.latitude, p.longitude);
                              return PlaceCard(
                                name: p.name,
                                type: p.type,
                                distanceMeters: dist,
                                onTap: () {
                                  _mapCtrl?.animateCamera(
                                    CameraUpdate.newLatLng(
                                      LatLng(p.latitude, p.longitude),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fallback widget when Google Maps is not available on the current platform.
class _MapPlaceholder extends StatelessWidget {
  final double lat;
  final double lng;
  const _MapPlaceholder({required this.lat, required this.lng});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade100,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_rounded, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Map view',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Add Google Maps API key for full map',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
