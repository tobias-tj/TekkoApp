import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/maps/map_destination_selector.dart';
import 'package:tekko/components/maps/map_preview_card.dart';
import 'package:tekko/components/maps/qr_share_preview_sheet.dart';
import 'package:tekko/features/api/data/bloc/maps/map_bloc.dart';
import 'package:tekko/features/api/data/models/create_list_map_dto.dart';
import 'package:tekko/features/api/data/models/create_map_dto.dart';
import 'package:tekko/features/api/data/models/get_maps_dto.dart';
import 'package:tekko/features/api/data/models/update_map_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/screens/accounts/map_dialog.dart';
import 'package:tekko/styles/app_colors.dart';

class AdminMapsScreen extends StatefulWidget {
  const AdminMapsScreen({super.key});

  @override
  State<AdminMapsScreen> createState() => _AdminMapsScreenState();
}

class _AdminMapsScreenState extends State<AdminMapsScreen> {
  final MapController _mapController = MapController();
  String _selectedType = 'Hogar';

  @override
  void initState() {
    super.initState();
    _getMapsData();
  }

  Future<void> _getMapsData() async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<MapBloc>().add(MapGetRequested(token: token));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron cargar los mapas')),
      );
    }
  }

  Future<Position> _resolveInitialPosition(GetMapsDto? existing) async {
    if (existing != null) {
      return Position(
        latitude: existing.latitud,
        longitude: existing.longitude,
        timestamp: DateTime.now(),
        accuracy: 0.0,
        altitude: 0.0,
        altitudeAccuracy: 0.0,
        heading: 0.0,
        headingAccuracy: 0.0,
        speed: 0.0,
        speedAccuracy: 0.0,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<void> _createOrUpdateLocation(GetMapsDto? existing) async {
    try {
      final initialPos = await _resolveInitialPosition(existing);
      if (!mounted) return;

      final confirmed = await showDialog<Position>(
        context: context,
        builder: (_) => MapDialog(initialPosition: initialPos),
      );

      if (confirmed == null || !mounted) return;

      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;

      if (existing == null) {
        final newMap = CreateMapDto(
          typeMap: _selectedType,
          latitude: confirmed.latitude,
          longitude: confirmed.longitude,
          token: token,
        );
        context.read<MapBloc>().add(
              MapCreatedRequested(
                createMapDto: CreateListMapDto(maps: [newMap]),
              ),
            );
      } else {
        final updatedMap = UpdateMapDto(
          id: existing.id,
          typeMap: existing.typeMap,
          latitude: confirmed.latitude,
          longitude: confirmed.longitude,
          token: token,
        );
        context
            .read<MapBloc>()
            .add(MapUpdateRequested(updateMapDto: updatedMap));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activa los permisos de ubicación para continuar'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
    }
  }

  Future<void> _previewAndShareQr(GetMapsDto mapInfo) async {
    final confirmed = await showQrSharePreviewSheet(
      context: context,
      destinationLabel: _selectedType,
      latitude: mapInfo.latitud,
      longitude: mapInfo.longitude,
    );

    if (confirmed && mounted) {
      context.push(
        '/qrMaps',
        extra: {
          'lat': mapInfo.latitud,
          'lng': mapInfo.longitude,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<MapBloc, MapState>(
        listener: (context, state) {
          if (state is MapCreateInfoSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.successGreen,
              ),
            );
          } else if (state is MapUpdateInfoSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.successGreen,
              ),
            );
          }
        },
        child: Column(
          children: [
            const TekkoHeaderBar(
              title: 'Ubicaciones Familiares',
              subtitle: 'Administra y comparte puntos seguros',
            ),
            Expanded(
              child: BlocBuilder<MapBloc, MapState>(
                builder: (context, state) {
                  final configuredTypes = state is MapGetInfoSuccess
                      ? state.getMapInfo.map((m) => m.typeMap).toSet()
                      : <String>{};

                  GetMapsDto? activeMap;
                  if (state is MapGetInfoSuccess) {
                    final matches = state.getMapInfo
                        .where((m) => m.typeMap == _selectedType)
                        .toList();
                    if (matches.isNotEmpty) {
                      activeMap = matches.first;
                    }
                  }

                  return Column(
                    children: [
                      MapDestinationSelector(
                        selectedType: _selectedType,
                        configuredTypes: configuredTypes,
                        onSelected: (type) =>
                            setState(() => _selectedType = type),
                      ),
                      Expanded(
                        child: _buildMapContent(state, activeMap),
                      ),
                      if (activeMap != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _createOrUpdateLocation(activeMap),
                                  icon: const Icon(
                                    Icons.edit_location_alt_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Editar punto'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      _previewAndShareQr(activeMap!),
                                  icon: const Icon(
                                    Icons.qr_code_2_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Compartir QR'),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapContent(MapState state, GetMapsDto? activeMap) {
    if (state is MapLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandChocolate),
      );
    }

    if (state is MapError) {
      return TekkoEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Error cargando ubicaciones',
        message: 'Revisa tu conexión e intenta de nuevo.',
        actionLabel: 'Reintentar',
        onAction: _getMapsData,
      );
    }

    if (state is MapGetInfoSuccess && activeMap == null) {
      return TekkoEmptyState(
        icon: Icons.add_location_alt_rounded,
        title: '«$_selectedType» sin ubicación',
        message:
            'Registra este punto para verlo en el mapa familiar o compartirlo cuando lo necesites.',
        actionLabel: 'Agregar ubicación',
        onAction: () => _createOrUpdateLocation(null),
      );
    }

    if (activeMap != null) {
      return MapPreviewCard(
        destinationLabel: _selectedType,
        coordinates: LatLng(activeMap.latitud, activeMap.longitude),
        mapController: _mapController,
      );
    }

    return const Center(
      child: CircularProgressIndicator(color: AppColors.brandChocolate),
    );
  }
}
