import 'package:flutter/material.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/get_operation_symbol.dart';

class MathBoardInputsCard extends StatelessWidget {
  final TextEditingController firstNumberController;
  final TextEditingController secondNumberController;
  final TextEditingController answerController;
  final String selectedOperation;
  final int? suggestedAnswer;
  final VoidCallback? onUseSuggestedAnswer;
  final VoidCallback onChanged;

  const MathBoardInputsCard({
    super.key,
    required this.firstNumberController,
    required this.secondNumberController,
    required this.answerController,
    required this.selectedOperation,
    required this.suggestedAnswer,
    this.onUseSuggestedAnswer,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderSoft, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandChocolate.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Escribe los números del ejercicio',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _NumberBox(
                controller: firstNumberController,
                hint: 'N° 1',
                onChanged: onChanged,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  getOperationSymbol(selectedOperation),
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: AppColors.brandChocolate,
                  ),
                ),
              ),
              _NumberBox(
                controller: secondNumberController,
                hint: 'N° 2',
                onChanged: onChanged,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: AppColors.borderSoft, thickness: 1.5),
          ),
          const Text(
            'Respuesta correcta esperada',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 170,
            child: TextField(
              controller: answerController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
              decoration: const InputDecoration(
                hintText: '= Resultado',
              ),
            ),
          ),
          if (suggestedAnswer != null && onUseSuggestedAnswer != null) ...[
            const SizedBox(height: 10),
            TextButton.icon(
              onPressed: onUseSuggestedAnswer,
              icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
              label: Text('Completar con $suggestedAnswer'),
            ),
          ],
        ],
      ),
    );
  }
}

class _NumberBox extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final VoidCallback onChanged;

  const _NumberBox({
    required this.controller,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        onChanged: (_) => onChanged(),
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
