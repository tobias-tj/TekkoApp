import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/admin/tasks/math_board_inputs_card.dart';
import 'package:tekko/components/admin/tasks/math_operation_selector.dart';
import 'package:tekko/components/common/tekko_header_bar.dart';
import 'package:tekko/features/api/data/bloc/task/task_bloc.dart';
import 'package:tekko/features/api/data/models/create_task_model.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/styles/app_colors.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key});

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  String _selectedOperation = 'suma';
  bool _isSaving = false;
  final TextEditingController _firstController = TextEditingController();
  final TextEditingController _secondController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  int? _computeSuggestedAnswer() {
    final n1 = int.tryParse(_firstController.text.trim());
    final n2 = int.tryParse(_secondController.text.trim());
    if (n1 == null || n2 == null) return null;

    switch (_selectedOperation) {
      case 'suma':
        return n1 + n2;
      case 'resta':
        return n1 - n2;
      case 'multiplicacion':
        return n1 * n2;
      case 'division':
        if (n2 == 0) return null;
        return n1 ~/ n2;
      default:
        return null;
    }
  }

  Future<void> _saveTask() async {
    if (_isSaving) return;

    if (_firstController.text.trim().isEmpty ||
        _secondController.text.trim().isEmpty ||
        _answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    final number1 = int.tryParse(_firstController.text.trim());
    final number2 = int.tryParse(_secondController.text.trim());
    final answer = int.tryParse(_answerController.text.trim());

    if (number1 == null || number2 == null || answer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa únicamente números enteros válidos'),
          backgroundColor: AppColors.warningAmber,
        ),
      );
      return;
    }

    if (_selectedOperation == 'division' && number2 == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se puede dividir por cero'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final token = await StorageUtils.getString('token');
      if (!mounted || token == null) {
        if (mounted) setState(() => _isSaving = false);
        return;
      }

      final formModel = CreateTaskModel(
        token: token,
        number1: number1,
        number2: number2,
        operation: _selectedOperation,
        correctAnswer: answer,
      );

      context.read<TaskBloc>().add(TaskRequested(taskModel: formModel));
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la tarea'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  void _handleBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed('adminTask');
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestedAnswer = _computeSuggestedAnswer();

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskSuccess) {
          _firstController.clear();
          _secondController.clear();
          _answerController.clear();
          setState(() => _isSaving = false);

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tarea guardada exitosamente'),
              backgroundColor: AppColors.successGreen,
            ),
          );
          _handleBack();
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
              title: 'Asignar Tarea',
              subtitle: 'Nuevo ejercicio matemático',
              showBack: true,
              onBack: _handleBack,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: Column(
                  children: [
                    MathBoardInputsCard(
                      firstNumberController: _firstController,
                      secondNumberController: _secondController,
                      answerController: _answerController,
                      selectedOperation: _selectedOperation,
                      suggestedAnswer: suggestedAnswer,
                      onChanged: () => setState(() {}),
                      onUseSuggestedAnswer: suggestedAnswer == null
                          ? null
                          : () {
                              setState(() {
                                _answerController.text =
                                    suggestedAnswer.toString();
                              });
                            },
                    ),
                    const SizedBox(height: 16),
                    MathOperationSelector(
                      selectedOperation: _selectedOperation,
                      onSelected: (op) =>
                          setState(() => _selectedOperation = op),
                    ),
                    const SizedBox(height: 22),
                    SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSaving ? null : _handleBack,
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _isSaving ? null : _saveTask,
                              icon: _isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_rounded),
                              label: Text(
                                _isSaving ? 'Guardando...' : 'Guardar tarea',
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
