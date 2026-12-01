import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/get_operation_symbol.dart';

class AnswerTaskScreen extends StatefulWidget {
  final Tasks task;

  const AnswerTaskScreen({super.key, required this.task});

  @override
  State<AnswerTaskScreen> createState() => _AnswerTaskScreenState();
}

class _AnswerTaskScreenState extends State<AnswerTaskScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isSaving = false;
  bool _hasSubmitted = false;
  int? _submittedAnswer;
  String? _answerError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop(_hasSubmitted);
    } else {
      context.go('/tasks');
    }
  }

  Future<void> _submitAnswer(int taskId) async {
    if (_isSaving || _hasSubmitted) return;
    final rawText = _controller.text.trim();
    if (rawText.isEmpty) {
      setState(() => _answerError = 'Escribe tu respuesta para continuar.');
      return;
    }

    final childAnswer = int.tryParse(rawText);
    if (childAnswer == null) {
      setState(() => _answerError = 'Escribe un número entero válido.');
      return;
    }

    setState(() {
      _answerError = null;
      _isSaving = true;
      _submittedAnswer = childAnswer;
    });

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }

      final updateTaskModel = UpdateTaskStatusDto(
        token: token,
        childAnswer: childAnswer,
        taskId: taskId,
      );

      context
          .read<TaskBloc>()
          .add(TaskUpdateRequested(updateTaskStatusDto: updateTaskModel));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      TekkoTopNotice.error(context, 'No se pudo guardar tu respuesta.');
    }
  }

  Future<void> _updateExperience(int points) async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<ExperienceBloc>().add(UpdateExperienceEvent(token, points));
    } catch (_) {
      if (!mounted) return;
      TekkoTopNotice.warning(
        context,
        'No pudimos sincronizar tu experiencia en este momento.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final operationSymbol = getOperationSymbol(task.operation);

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) async {
        if (state is TaskUpdateSuccess) {
          if (_hasSubmitted) return;
          final isCorrect =
              state.isCorrect ?? (_submittedAnswer == widget.task.correctanswer);
          final earnedExp = state.earnedExp > 0
              ? state.earnedExp
              : (isCorrect ? 5 : 2);
          final shouldCelebrateLevelUp =
              state.leveledUp && state.experience != null;
          final celebratedLevel = state.experience?.level;
          final router = GoRouter.of(context);
          final experienceBloc = context.read<ExperienceBloc>();

          setState(() {
            _isSaving = false;
            _hasSubmitted = true;
          });

          if (state.alreadyCompleted) {
            TekkoTopNotice.info(
              context,
              'Esta tarea ya había sido registrada.',
            );
          } else if (isCorrect) {
            TekkoTopNotice.success(
              context,
              '¡Respuesta correcta! Ganaste +$earnedExp XP.',
            );
          } else {
            TekkoTopNotice.info(
              context,
              'Casi lo logras. La respuesta era ${widget.task.correctanswer} (+$earnedExp XP).',
            );
          }

          if (state.experience != null) {
            final token = await StorageUtils.getString('token');
            if (mounted) {
              experienceBloc.add(
                ApplyExperienceSnapshotEvent(
                  state.experience!,
                  token: token,
                ),
              );
            }
          } else if (!state.alreadyCompleted) {
            await _updateExperience(earnedExp);
          }

          await Future<void>.delayed(const Duration(milliseconds: 1100));
          if (!mounted) return;
          if (router.canPop()) {
            router.pop(true);
          } else {
            router.go('/tasks');
          }
          if (shouldCelebrateLevelUp && celebratedLevel != null) {
            router.pushNamed('levelUp', extra: celebratedLevel);
          }
        } else if (state is TaskError) {
          setState(() => _isSaving = false);
          TekkoTopNotice.error(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.brandCream,
        body: TekkoKidSceneryBackground(
          child: Column(
            children: [
              TekkoHeaderBar(
                title: 'Resolver Reto',
                subtitle: 'Desafío #${task.taskid} · ¡Suma +5 estrellitas!',
                showBack: true,
                onBack: _handleBack,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  child: Column(
                    children: [
                      Lottie.asset(
                        'assets/animations/homework.json',
                        repeat: true,
                        width: 140,
                        height: 140,
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBF5),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFFE7C294),
                            width: 2,
                          ),
                          boxShadow: [
                            const BoxShadow(
                              color: Color(0xFFD9A86F),
                              offset: Offset(0, 6),
                            ),
                            BoxShadow(
                              color: AppColors.brandChocolate
                                  .withValues(alpha: 0.10),
                              blurRadius: 16,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              '¿Cuánto da esta operación?',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFF1D4),
                                    Color(0xFFFFDE9E),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFE5AE63),
                                  width: 1.6,
                                ),
                              ),
                              child: Text(
                                '${task.number1} $operationSymbol ${task.number2}',
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.brandChocolate,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            TextField(
                              controller: _controller,
                              enabled: !_isSaving && !_hasSubmitted,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Escribe el número aquí',
                                errorText: _answerError,
                              ),
                              onChanged: (_) {
                                if (_answerError != null) {
                                  setState(() => _answerError = null);
                                }
                              },
                              onSubmitted: (_) => _submitAnswer(task.taskid),
                            ),
                            const SizedBox(height: 22),
                            TekkoTactileButton(
                              label: _hasSubmitted
                                  ? '¡Respuesta registrada!'
                                  : _isSaving
                                      ? 'Comprobando…'
                                      : '¡Comprobar respuesta!',
                              icon: Icons.check_circle_rounded,
                              variant: _hasSubmitted
                                  ? TekkoButtonVariant.gold
                                  : TekkoButtonVariant.coral,
                              loading: _isSaving,
                              onPressed: (_isSaving || _hasSubmitted)
                                  ? null
                                  : () => _submitAnswer(task.taskid),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
