import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/admin/forms/tekko_datetime_field.dart';
import 'package:tekko/components/admin/forms/tekko_form_section_card.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/activity/activity_bloc.dart';
import 'package:tekko/features/api/data/models/form_activity_model.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/ad_helper.dart';

class CreateActivityScreen extends StatefulWidget {
  const CreateActivityScreen({super.key});

  @override
  State<CreateActivityScreen> createState() => _CreateActivityScreenState();
}

class _CreateActivityScreenState extends State<CreateActivityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  InterstitialAd? _interstitialAd;
  bool _isSubmitting = false;
  DateTime? _startTime;
  DateTime? _endTime;
  int? _selectedExperience = 10;
  String? _scheduleError;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _interstitialAd?.setImmersiveMode(true);
          _interstitialAd?.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
          );
          _interstitialAd?.show();
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final selected = await pickTekkoDateTime(
      context: context,
      initialDate: isStart ? _startTime : (_endTime ?? _startTime),
      minDate: isStart ? DateTime.now() : (_startTime ?? DateTime.now()),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startTime = selected;
        _scheduleError = null;
        if (_endTime != null && !_endTime!.isAfter(selected)) {
          _endTime = selected.add(const Duration(hours: 1));
        }
      } else {
        if (_startTime != null && !selected.isAfter(_startTime!)) {
          _scheduleError =
              'La hora de vencimiento debe ser posterior a la de inicio.';
        } else {
          _endTime = selected;
          _scheduleError = null;
        }
      }
    });
  }

  Future<void> _submitForm() async {
    if (_isSubmitting) return;

    final isFormValid = _formKey.currentState!.validate();

    if (_startTime == null || _endTime == null) {
      setState(() {
        _scheduleError = 'Selecciona la fecha de inicio y la de vencimiento.';
      });
      return;
    }

    if (!_endTime!.isAfter(_startTime!)) {
      setState(() {
        _scheduleError =
            'La fecha de vencimiento debe ser posterior a la de inicio.';
      });
      return;
    }

    if (!isFormValid) return;

    setState(() {
      _scheduleError = null;
      _isSubmitting = true;
    });

    final token = await StorageUtils.getString('token');
    if (!mounted || token == null) {
      if (mounted) setState(() => _isSubmitting = false);
      return;
    }

    final detail = Detail(
      startActivityTime: _startTime!,
      expirationActivityTime: _endTime!,
      titleActivity: _titleController.text.trim(),
      descriptionActivity: _descriptionController.text.trim(),
      experienceActivity: _selectedExperience ?? 10,
    );

    context.read<ActivityBloc>().add(
          ActivityRequested(
            activityModel: FormActivityModel(detail: detail, token: token),
          ),
        );
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('adminHome');
    }
  }

  @override
  Widget build(BuildContext context) {
    const quickXpValues = [5, 10, 15, 20, 30, 50];

    return BlocListener<ActivityBloc, ActivityState>(
      listener: (context, state) async {
        if (state is ActivitySuccess) {
          setState(() => _isSubmitting = false);
          TekkoTopNotice.success(context, '¡Actividad creada con éxito!');

          int count = await StorageUtils.getInt('activity_counter') ?? 0;
          count++;
          if (count >= 3) {
            _loadInterstitial();
            count = 0;
          }
          await StorageUtils.setInt('activity_counter', count);

          if (!context.mounted) return;
          context.goNamed('adminHome');
        } else if (state is ActivityError) {
          setState(() => _isSubmitting = false);
          TekkoTopNotice.error(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.brandCream,
        body: Column(
          children: [
            TekkoHeaderBar(
              title: 'Asignar Actividad',
              subtitle: 'Prepara una rutina guiada para hoy',
              showBack: true,
              onBack: _handleBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TekkoFormSectionCard(
                        icon: HugeIcons.strokeRoundedText,
                        title: 'Título de la actividad',
                        helperText: 'Ej.: Ordenar juguetes, Leer juntos',
                        child: TextFormField(
                          controller: _titleController,
                          decoration: const InputDecoration(
                            hintText: 'Escribe un título claro y breve',
                          ),
                          validator: (value) =>
                              (value == null || value.trim().isEmpty)
                                  ? 'Ingresa el título de la actividad'
                                  : null,
                        ),
                      ),
                      TekkoFormSectionCard(
                        icon: HugeIcons.strokeRoundedDocumentValidation,
                        title: 'Descripción opcional',
                        helperText: 'Pasos o detalles para realizarla juntos',
                        child: TextFormField(
                          controller: _descriptionController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            hintText: 'Describe en pocas palabras la actividad...',
                          ),
                        ),
                      ),
                      TekkoFormSectionCard(
                        icon: HugeIcons.strokeRoundedStar,
                        title: 'Recompensa de experiencia',
                        helperText: 'Puntos que sumará al completarla',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: quickXpValues.map((xp) {
                                final isSelected = _selectedExperience == xp;
                                return ChoiceChip(
                                  label: Text('+$xp XP'),
                                  selected: isSelected,
                                  onSelected: (_) => setState(
                                    () => _selectedExperience = xp,
                                  ),
                                  selectedColor: AppColors.brandChocolate,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                  showCheckmark: false,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            DropdownButtonFormField<int>(
                              initialValue: _selectedExperience,
                              decoration: const InputDecoration(
                                hintText: 'O elige otro puntaje (1 a 50)',
                              ),
                              items: List.generate(50, (index) {
                                final value = index + 1;
                                return DropdownMenuItem(
                                  value: value,
                                  child: Text('$value puntos de experiencia'),
                                );
                              }),
                              onChanged: (value) {
                                setState(() => _selectedExperience = value);
                              },
                              validator: (value) => value == null
                                  ? 'Selecciona los puntos de experiencia'
                                  : null,
                            ),
                          ],
                        ),
                      ),
                      TekkoFormSectionCard(
                        icon: HugeIcons.strokeRoundedCalendarAdd01,
                        title: 'Horario',
                        helperText: 'Cuándo empieza y hasta qué hora está disponible',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TekkoDateTimeField(
                              placeholder: 'Seleccionar inicio',
                              value: _startTime,
                              onTap: () => _pickDateTime(isStart: true),
                            ),
                            const SizedBox(height: 10),
                            TekkoDateTimeField(
                              placeholder: 'Seleccionar vencimiento',
                              value: _endTime,
                              onTap: () => _pickDateTime(isStart: false),
                            ),
                            if (_scheduleError != null) ...[
                              const SizedBox(height: 8),
                              Semantics(
                                liveRegion: true,
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: 16,
                                      color: AppColors.dangerRed,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        _scheduleError!,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.dangerRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SafeArea(
                        top: false,
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isSubmitting ? null : _handleBack,
                                child: const Text('Cancelar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _isSubmitting ? null : _submitForm,
                                icon: _isSubmitting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded),
                                label: Text(
                                  _isSubmitting
                                      ? 'Guardando...'
                                      : 'Guardar actividad',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
