import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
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
  int? _submittedAnswer;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/tasks');
    }
  }

  Future<void> _submitAnswer(int taskId) async {
    if (_isSaving) return;
    final rawText = _controller.text.trim();
    if (rawText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe una respuesta')),
      );
      return;
    }

    final childAnswer = int.tryParse(rawText);
    if (childAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor escribe un número válido')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _submittedAnswer = childAnswer;
    });

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la respuesta')),
      );
    }
  }

  Future<void> _updateExperience(int points) async {
    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) return;
      context.read<ExperienceBloc>().add(UpdateExperienceEvent(token, points));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar la experiencia')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final operationSymbol = getOperationSymbol(task.operation);

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskUpdateSuccess) {
          final isCorrect = _submittedAnswer == widget.task.correctanswer;
          setState(() => _isSaving = false);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isCorrect
                    ? '¡Respuesta correcta! Ganaste +5 XP'
                    : 'Casi lo logras. La respuesta correcta era ${widget.task.correctanswer} (+2 XP)',
              ),
              backgroundColor:
                  isCorrect ? AppColors.successGreen : AppColors.warningAmber,
              duration: const Duration(seconds: 2),
            ),
          );

          _updateExperience(isCorrect ? 5 : 2);
          _controller.clear();

          Future.delayed(const Duration(milliseconds: 1800), () {
            if (!mounted) return;
            _handleBack();
          });
        } else if (state is TaskError) {
          setState(() => _isSaving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.dangerRed,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.brandCream,
        body: Column(
          children: [
            TekkoHeaderBar(
              title: 'Resolver Tarea',
              subtitle: 'Desafío #${task.taskid}',
              showBack: true,
              onBack: _handleBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  children: [
                    Lottie.asset(
                      'assets/animations/homework.json',
                      repeat: true,
                      width: 140,
                      height: 140,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: AppColors.borderSoft,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                AppColors.brandChocolate.withValues(alpha: 0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            '¿Cuánto es?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.brandOrange.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Text(
                              '${task.number1} $operationSymbol ${task.number2}',
                              style: const TextStyle(
                                fontSize: 38,
                                fontWeight: FontWeight.w900,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextField(
                            controller: _controller,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Escribe tu respuesta',
                            ),
                            onSubmitted: (_) => _submitAnswer(task.taskid),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isSaving
                                  ? null
                                  : () => _submitAnswer(task.taskid),
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_rounded),
                              label: Text(
                                _isSaving
                                    ? 'Comprobando...'
                                    : 'Comprobar respuesta',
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
          ],
        ),
      ),
    );
  }
}
