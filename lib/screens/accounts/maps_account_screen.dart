import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/tekko_account_page.dart';
import 'package:tekko/features/api/data/bloc/maps/map_bloc.dart';
import 'package:tekko/features/api/data/models/create_list_map_dto.dart';
import 'package:tekko/features/api/data/models/create_map_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/screens/accounts/map_dialog.dart';
import 'package:tekko/styles/app_colors.dart';

class MapsAccountScreen extends StatefulWidget {
  const MapsAccountScreen({super.key});

  @override
  State<MapsAccountScreen> createState() => _MapsAccountScreenState();
}

class _MapsAccountScreenState extends State<MapsAccountScreen> {
  static const List<String> _locations = [
    'Hogar',
    'Trabajo Papá',
    'Trabajo Mamá',
    'Escuela',
  ];

  final Map<String, Position?> _selectedLocations = {};
  bool _isLocating = false;
  bool _isSubmitting = false;
  String? _validationError;

  Future<void> _selectLocation(String label) async {
    if (_isLocating || _isSubmitting) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (!mounted) return;

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      TekkoTopNotice.warning(
        context,
        'Activa el permiso de ubicación en tu teléfono para elegir el punto.',
      );
      return;
    }

    setState(() => _isLocating = true);

    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );

      if (!mounted) return;

      final confirmed = await showDialog<Position>(
        context: context,
        builder: (_) => MapDialog(initialPosition: position),
      );

      if (confirmed != null && mounted) {
        setState(() {
          _selectedLocations[label] = confirmed;
          if (label == 'Hogar') _validationError = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.warning(
        context,
        'No pudimos obtener tu ubicación actual. Verifica que el GPS esté encendido.',
      );
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || _isLocating) return;

    if (_selectedLocations['Hogar'] == null) {
      setState(() {
        _validationError = 'Registra al menos la ubicación del Hogar para continuar.';
      });
      return;
    }

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) {
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    final maps = _selectedLocations.entries
        .where((entry) => entry.value != null)
        .map(
          (entry) => CreateMapDto(
            typeMap: entry.key,
            latitude: entry.value!.latitude,
            longitude: entry.value!.longitude,
            token: token,
          ),
        )
        .toList();

    context.read<MapBloc>().add(
          MapCreatedRequested(createMapDto: CreateListMapDto(maps: maps)),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapBloc, MapState>(
      listener: (context, state) {
        if (state is MapCreateInfoSuccess) {
          setState(() => _isSubmitting = false);
          TekkoTopNotice.success(context, 'Ubicaciones guardadas con éxito');
          context.go('/home');
        } else if (state is MapError) {
          setState(() => _isSubmitting = false);
          TekkoTopNotice.error(context, state.message);
        }
      },
      child: TekkoAccountPage(
        title: 'Lugares familiares',
        subtitle:
            'Establece puntos seguros de referencia. La ubicación del Hogar es obligatoria.',
        children: [
          for (final loc in _locations) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: _selectedLocations[loc] != null
                    ? AppColors.successBg
                    : const Color(0xFFFFF6E8),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: (_isLocating || _isSubmitting)
                      ? null
                      : () => _selectLocation(loc),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedLocations[loc] != null
                            ? AppColors.successGreen
                            : const Color(0xFFE2B481),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedLocations[loc] != null
                              ? Icons.check_circle_rounded
                              : Icons.add_location_alt_rounded,
                          color: _selectedLocations[loc] != null
                              ? AppColors.successGreen
                              : AppColors.brandChocolate,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            loc == 'Hogar' ? 'Hogar (obligatorio)' : loc,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _selectedLocations[loc] != null
                              ? 'Cambiar'
                              : 'Elegir',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandChocolateSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (_validationError != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.info_rounded,
                  size: 16,
                  color: Color(0xFFD63B2F),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _validationError!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD63B2F),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          TekkoTactileButton(
            label: _isSubmitting ? 'Guardando…' : 'Guardar y continuar',
            icon: Icons.check_rounded,
            variant: TekkoButtonVariant.gold,
            loading: _isSubmitting,
            onPressed: _isLocating ? null : _submit,
          ),
        ],
      ),
    );
  }
}
