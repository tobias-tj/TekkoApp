import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/maps/map_destination_selector.dart';
import 'package:tekko/components/maps/map_preview_card.dart';
import 'package:tekko/features/api/data/bloc/maps/map_bloc.dart';
import 'package:tekko/features/api/data/models/get_maps_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class MapsScreen extends StatefulWidget {
  const MapsScreen({super.key});

  @override
  State<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends State<MapsScreen> {
  final MapController _mapController = MapController();
  String _selectedType = 'Hogar';
  List<GetMapsDto>? _cachedMaps;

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
      TekkoTopNotice.error(context, 'No pudimos cargar las ubicaciones.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.brandCream,
      body: BlocListener<MapBloc, MapState>(
        listener: (context, state) {
          if (state is MapGetInfoSuccess) {
            setState(() => _cachedMaps = state.getMapInfo);
          } else if (state is MapError && _cachedMaps != null) {
            TekkoTopNotice.warning(context, state.message);
          }
        },
        child: TekkoKidSceneryBackground(
          child: Column(
            children: [
              const TekkoHeaderBar(
                title: 'Mis Lugares',
                subtitle: 'Tus lugares familiares importantes',
                showMascotBadge: true,
              ),
              Expanded(
                child: BlocBuilder<MapBloc, MapState>(
                  builder: (context, state) {
                    final maps = state is MapGetInfoSuccess
                        ? state.getMapInfo
                        : _cachedMaps;
                    final configuredTypes =
                        maps?.map((m) => m.typeMap).toSet() ?? <String>{};

                    return Column(
                      children: [
                        MapDestinationSelector(
                          selectedType: _selectedType,
                          configuredTypes: configuredTypes,
                          onSelected: (type) {
                            setState(() => _selectedType = type);
                          },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _buildMapArea(state, maps),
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
      ),
    );
  }

  Widget _buildMapArea(MapState state, List<GetMapsDto>? maps) {
    if (state is MapLoading && maps == null) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.brandChocolate),
      );
    }

    if (state is MapError && maps == null) {
      return TekkoEmptyState(
        icon: Icons.map_outlined,
        title: 'No se pudo cargar el mapa',
        message: state.message,
        actionLabel: 'Reintentar',
        onAction: _getMapsData,
      );
    }

    if (maps != null) {
      final matches = maps.where((m) => m.typeMap == _selectedType).toList();

      if (matches.isEmpty) {
        return TekkoEmptyState(
          icon: Icons.location_off_rounded,
          title: '«$_selectedType» aún no está guardado',
          message:
              'Un adulto puede registrar esta ubicación desde el Modo Adulto.',
        );
      }

      final mapInfo = matches.first;
      return MapPreviewCard(
        destinationLabel: _selectedType,
        coordinates: LatLng(mapInfo.latitud, mapInfo.longitude),
        mapController: _mapController,
      );
    }

    return const Center(
      child: CircularProgressIndicator(color: AppColors.brandChocolate),
    );
  }
}
