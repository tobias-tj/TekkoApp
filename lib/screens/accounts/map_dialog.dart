import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:tekko/features/api/data/maps/map_client.dart';
import 'package:tekko/features/core/constants/map_constants.dart';
import 'package:tekko/styles/app_colors.dart';

class MapDialog extends StatefulWidget {
  final Position initialPosition;

  const MapDialog({
    super.key,
    required this.initialPosition,
  });

  @override
  State<MapDialog> createState() => MapDialogState();
}

class MapDialogState extends State<MapDialog> {
  late LatLng _selected;
  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();
  String? _searchError;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _selected = LatLng(
      widget.initialPosition.latitude,
      widget.initialPosition.longitude,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _searchLocation() async {
    final query = _searchController.text.trim();
    if (query.isEmpty || _isSearching) return;

    setState(() {
      _searchError = null;
      _isSearching = true;
    });

    final latLng = await getCoordinatesFromAddress(query);
    if (!mounted) return;

    if (latLng != null) {
      setState(() {
        _selected = latLng;
        _isSearching = false;
      });
      _mapController.move(latLng, 15);
    } else {
      setState(() {
        _isSearching = false;
        _searchError = 'No encontramos esa dirección. Intenta ser más específico o toca el mapa.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Dialog(
      backgroundColor: AppColors.surfaceWarm,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Seleccionar punto en el mapa',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Busca una calle o toca directamente el mapa.',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: (_) {
                if (_searchError != null) setState(() => _searchError = null);
              },
              onSubmitted: (_) => _searchLocation(),
              decoration: InputDecoration(
                hintText: 'Buscar dirección o ciudad...',
                errorText: _searchError,
                errorMaxLines: 2,
                suffixIcon: IconButton(
                  tooltip: 'Buscar',
                  icon: _isSearching
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.brandChocolate,
                          ),
                        )
                      : const Icon(Icons.search_rounded),
                  onPressed: _isSearching ? null : _searchLocation,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: (size.height * 0.40).clamp(220.0, 340.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _selected,
                    initialZoom: 15.0,
                    onTap: (_, latlng) {
                      setState(() {
                        _selected = latlng;
                        _searchError = null;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: MapConstants.streetsTileUrlTemplate,
                      userAgentPackageName: MapConstants.userAgentPackageName,
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _selected,
                          width: 48,
                          height: 48,
                          child: const Icon(
                            Icons.location_on,
                            size: 42,
                            color: AppColors.dangerRed,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        Position(
                          latitude: _selected.latitude,
                          longitude: _selected.longitude,
                          timestamp: DateTime.now(),
                          accuracy: 0.0,
                          altitude: 0.0,
                          altitudeAccuracy: 0.0,
                          heading: 0.0,
                          headingAccuracy: 0.0,
                          speed: 0.0,
                          speedAccuracy: 0.0,
                        ),
                      );
                    },
                    child: const Text('Confirmar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
