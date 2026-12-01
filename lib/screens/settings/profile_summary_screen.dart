import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/setting/setting_bloc.dart';
import 'package:tekko/features/api/data/models/details_profile_dto.dart';
import 'package:tekko/features/api/data/models/update_profile_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class ProfileSummaryScreen extends StatefulWidget {
  final DetailsProfileDto profile;

  const ProfileSummaryScreen({super.key, required this.profile});

  @override
  State<ProfileSummaryScreen> createState() => _ProfileSummaryScreenState();
}

class _ProfileSummaryScreenState extends State<ProfileSummaryScreen> {
  late final TextEditingController _parentNameController;
  late final TextEditingController _childrenNameController;
  late final TextEditingController _ageController;
  bool _isEditing = false;
  bool _isLoading = false;

  String? _parentError;
  String? _childError;
  String? _ageError;

  bool _hasChanges() {
    return _parentNameController.text.trim() != widget.profile.parentName ||
        _childrenNameController.text.trim() != widget.profile.childName ||
        _ageController.text.trim() != widget.profile.age.toString();
  }

  @override
  void initState() {
    super.initState();
    _parentNameController =
        TextEditingController(text: widget.profile.parentName)
          ..addListener(_onFieldChanged);
    _childrenNameController =
        TextEditingController(text: widget.profile.childName)
          ..addListener(_onFieldChanged);
    _ageController = TextEditingController(text: widget.profile.age.toString())
      ..addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _parentNameController.dispose();
    _childrenNameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    if (_isLoading) return;

    final parentName = _parentNameController.text.trim();
    final childName = _childrenNameController.text.trim();
    final age = int.tryParse(_ageController.text.trim());

    setState(() {
      _parentError =
          parentName.isEmpty ? 'Ingresa el nombre del adulto' : null;
      _childError = childName.isEmpty ? 'Ingresa el nombre del niño/a' : null;
      _ageError = (age == null || age < 0 || age > 25)
          ? 'Ingresa una edad válida (0 a 25)'
          : null;
    });

    if (_parentError != null || _childError != null || _ageError != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final updateProfileData = UpdateProfileDto(
        token: token,
        nameParent: parentName,
        nameChildren: childName,
        age: age!,
      );

      context.read<SettingBloc>().add(
            SettingUpdateProfileRequested(updateProfileDto: updateProfileData),
          );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      TekkoTopNotice.error(context, 'No se pudieron guardar los cambios');
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('adminSettings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SettingBloc, SettingState>(
      listener: (context, state) {
        if (state is SettingUpdateProfileSuccess) {
          setState(() => _isLoading = false);
          TekkoTopNotice.success(context, state.message);
          _handleBack();
        } else if (state is SettingError) {
          setState(() => _isLoading = false);
          TekkoTopNotice.error(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.brandCream,
        body: Column(
          children: [
            TekkoHeaderBar(
              title: 'Perfil Familiar',
              subtitle: _isEditing ? 'Modo edición activo' : 'Datos y resumen',
              showBack: true,
              onBack: _handleBack,
              trailing: IconButton(
                tooltip: _isEditing ? 'Cancelar edición' : 'Editar datos',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.14),
                  minimumSize: const Size(44, 44),
                ),
                icon: Icon(
                  _isEditing ? Icons.close_rounded : Icons.edit_rounded,
                  color: AppColors.brandOrange,
                ),
                onPressed: () => setState(() {
                  _isEditing = !_isEditing;
                  _parentError = null;
                  _childError = null;
                  _ageError = null;
                }),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 10),
                      child: Text(
                        'Información familiar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    _ProfileFieldCard(
                      icon: HugeIcons.strokeRoundedUser,
                      label: 'Nombre del adulto responsable',
                      value: widget.profile.parentName,
                      controller: _parentNameController,
                      errorText: _parentError,
                      isEditing: _isEditing,
                    ),
                    _ProfileFieldCard(
                      icon: HugeIcons.strokeRoundedKid,
                      label: 'Nombre del niño/a',
                      value: widget.profile.childName,
                      controller: _childrenNameController,
                      errorText: _childError,
                      isEditing: _isEditing,
                    ),
                    _ProfileFieldCard(
                      icon: HugeIcons.strokeRoundedArrangeByNumbersOne9,
                      label: 'Edad del niño/a',
                      value: '${widget.profile.age} años',
                      controller: _ageController,
                      errorText: _ageError,
                      isEditing: _isEditing,
                      isNumber: true,
                    ),
                    _ProfileFieldCard(
                      icon: HugeIcons.strokeRoundedMailAccount01,
                      label: 'Correo registrado',
                      value: widget.profile.email,
                      isEditing: false,
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 10),
                      child: Text(
                        'Resumen de actividad',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Actividades creadas',
                            value:
                                '${widget.profile.totalActivitiesCreatedByParent}',
                            icon: Icons.assignment_outlined,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Completadas',
                            value:
                                '${widget.profile.totalCompletedActivitiesByChild}',
                            icon: Icons.check_circle_outline_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _isEditing
            ? SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: ElevatedButton.icon(
                    onPressed:
                        (_hasChanges() && !_isLoading) ? _saveChanges : null,
                    icon: _isLoading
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
                      _isLoading ? 'Guardando...' : 'Guardar cambios',
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _ProfileFieldCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final TextEditingController? controller;
  final String? errorText;
  final bool isEditing;
  final bool isNumber;

  const _ProfileFieldCard({
    required this.icon,
    required this.label,
    required this.value,
    this.controller,
    this.errorText,
    required this.isEditing,
    this.isNumber = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.brandOrange.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 20, color: AppColors.brandChocolate),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                if (isEditing && controller != null)
                  TextField(
                    controller: controller,
                    keyboardType:
                        isNumber ? TextInputType.number : TextInputType.text,
                    decoration: InputDecoration(
                      errorText: errorText,
                      errorMaxLines: 2,
                    ),
                  )
                else
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.brandChocolate, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
