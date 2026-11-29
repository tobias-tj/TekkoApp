import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:tekko/features/core/constants/map_constants.dart';
import 'package:tekko/styles/app_colors.dart';

class MapPreviewCard extends StatelessWidget {
  final String destinationLabel;
  final LatLng coordinates;
  final MapController mapController;

  const MapPreviewCard({
    super.key,
    required this.destinationLabel,
    required this.coordinates,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
                key: ValueKey(
                  '${destinationLabel}_${coordinates.latitude}_${coordinates.longitude}',
                ),
                mapController: mapController,
                options: MapOptions(
                  initialCenter: coordinates,
                  initialZoom: 16.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: MapConstants.streetsTileUrlTemplate,
                    tileProvider: NetworkTileProvider(),
                    userAgentPackageName: MapConstants.userAgentPackageName,
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: coordinates,
                        width: 56,
                        height: 56,
                        child: const Icon(
                          Icons.location_pin,
                          color: AppColors.dangerRed,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandChocolate.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.place_rounded,
                      size: 16,
                      color: AppColors.brandOrange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      destinationLabel,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
