import 'package:flutter/material.dart';
import 'package:tekko/features/api/data/models/get_task_dto.dart';
import 'package:tekko/styles/app_colors.dart';
import 'package:tekko/utils/get_operation_symbol.dart';

class KidMathTaskCard extends StatefulWidget {
  final Tasks task;
  final VoidCallback onTap;

  const KidMathTaskCard({
    super.key,
    required this.task,
    required this.onTap,
  });

  @override
  State<KidMathTaskCard> createState() => _KidMathTaskCardState();
}

class _KidMathTaskCardState extends State<KidMathTaskCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final operation = getOperationSymbol(widget.task.operation);
    final yOffset = _pressed ? 2.5 : 0.0;
    final lip = _pressed ? 2.0 : 4.5;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          transform: Matrix4.translationValues(0, yOffset, 0),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFBF5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFE7C294), width: 1.8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFD8A467),
                offset: Offset(0, lip),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFF0CF), Color(0xFFFFD485)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/iconStar.png',
                  width: 30,
                  height: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reto #${widget.task.taskid} · +5 XP',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.brandChocolateSoft,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.task.number1} $operation ${widget.task.number2} = ?',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFFF866E), Color(0xFFEC5A42)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xFFB53724),
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: const Text(
                  '¡Jugar!',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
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
