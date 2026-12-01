import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/components/account/tekko_tactile_button.dart';
import 'package:tekko/components/input_account.dart';
import 'package:tekko/components/math_question.dart';
import 'package:tekko/components/tekko_account_page.dart';
import 'package:tekko/styles/app_colors.dart';

typedef ChildAccountDraft = ({String name, int age});

class CreateAccountStep extends StatefulWidget {
  const CreateAccountStep({super.key});

  @override
  State<CreateAccountStep> createState() => _CreateAccountStepState();
}

class _CreateAccountStepState extends State<CreateAccountStep> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  int _step = 0;
  String? _error;
  late MathQuestion _question;
  late List<int> _answers;

  @override
  void initState() {
    super.initState();
    _newQuestion();
  }

  void _newQuestion() {
    _question = generateMathQuestion();
    _answers = [_question.correctAnswer, ..._question.incorrectAnswers]
      ..shuffle();
  }

  void _advance() {
    final age = int.tryParse(_age.text.trim(), radix: 10);
    final error = switch (_step) {
      0 when _name.text.trim().isEmpty => 'Escribe el nombre para continuar.',
      1 when _age.text.trim().isEmpty => 'Escribe la edad para continuar.',
      1 when age == null || age < 0 || age > 17 =>
        'Ingresa una edad en años, del 0 al 17.',
      _ => null,
    };
    if (error == null) FocusScope.of(context).unfocus();
    setState(() {
      _error = error;
      if (error == null) _step++;
    });
  }

  void _back() {
    if (_step == 0) {
      context.goNamed('welcome');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _step--;
    });
  }

  void _answer(int answer) {
    if (answer != _question.correctAnswer) {
      setState(() {
        _error = 'Esa respuesta no coincide. Intenta con esta operación.';
        _newQuestion();
      });
      return;
    }
    final ChildAccountDraft draft = (
      name: _name.text.trim(),
      age: int.parse(_age.text.trim(), radix: 10),
    );
    context.pushNamed('register', extra: draft);
  }

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0 && context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: TekkoAccountPage(
        title: switch (_step) {
          0 => '¿Cómo te llamas?',
          1 => '¿Cuántos años tienes?',
          _ => 'Ahora le toca a un adulto',
        },
        subtitle: switch (_step) {
          0 => 'Escribe el nombre del niño o la niña.',
          1 => 'Escribe la edad en años cumplidos.',
          _ => 'Elige la respuesta correcta para continuar al registro.',
        },
        badge: _StepProgressBadgeRow(currentStep: _step),
        onBack: _back,
        children: [
          if (_step < 2) ...[
            if (_step == 1 && _name.text.trim().isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brandOrange.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.pets_rounded,
                      size: 16,
                      color: AppColors.brandChocolate,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '¡Qué lindo nombre, ${_name.text.trim()}!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.brandChocolate,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            InputAccount(
              key: ValueKey(_step),
              hintText: _step == 0 ? 'Nombre' : 'Edad en años',
              prefixIcon: _step == 0
                  ? Icons.sentiment_very_satisfied_rounded
                  : Icons.cake_rounded,
              isPass: false,
              inputType: _step == 0 ? TextInputType.name : TextInputType.number,
              inputController: _step == 0 ? _name : _age,
              errorText: _error,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              onSubmitted: (_) => _advance(),
            ),
            const SizedBox(height: 20),
            TekkoTactileButton(
              label: 'Continuar',
              icon: Icons.arrow_forward_rounded,
              variant: TekkoButtonVariant.gold,
              onPressed: _advance,
            ),
          ] else ...[
            // Pizarrón cálido para la verificación adulta
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFFF1D6),
                    Color(0xFFFDE0B2),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE3B178),
                  width: 1.6,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.brandChocolate.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          size: 15,
                          color: AppColors.brandChocolate,
                        ),
                        SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Paso para mamá, papá o tutor',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.brandChocolate,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _question.question,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.brandChocolate,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null) ...[
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.dangerBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE05246).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.refresh_rounded,
                        size: 18,
                        color: Color(0xFFD63B2F),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD63B2F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            // Cuadrícula 2x2 compacta y táctil de respuestas
            Column(
              children: [
                for (var row = 0; row < _answers.length; row += 2) ...[
                  if (row > 0) const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MathAnswerTile(
                          value: _answers[row],
                          onTap: () => _answer(_answers[row]),
                        ),
                      ),
                      if (row + 1 < _answers.length) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MathAnswerTile(
                            value: _answers[row + 1],
                            onTap: () => _answer(_answers[row + 1]),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StepProgressBadgeRow extends StatelessWidget {
  final int currentStep;

  const _StepProgressBadgeRow({required this.currentStep});

  static const _labels = ['Nombre', 'Edad', 'Adulto'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final isDone = index < currentStep;
            final isActive = index == currentStep;

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.brandChocolate
                        : (isDone
                            ? AppColors.brandOrange.withValues(alpha: 0.45)
                            : const Color(0xFFF7E6CE)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.pets_rounded,
                        size: 13,
                        color: isActive
                            ? AppColors.brandOrange
                            : AppColors.brandChocolate,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        _labels[index],
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isActive
                              ? Colors.white
                              : AppColors.brandChocolate,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index < 2)
                  Container(
                    width: 14,
                    height: 2.5,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: isDone
                          ? AppColors.brandChocolate
                          : const Color(0xFFE5C49B),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            );
          }),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: 'Paso ${currentStep + 1} de 3',
          child: Text(
            'Paso ${currentStep + 1} de 3',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _MathAnswerTile extends StatelessWidget {
  final int value;
  final VoidCallback onTap;

  const _MathAnswerTile({
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFFF6E8),
          foregroundColor: AppColors.brandChocolate,
          side: const BorderSide(
            color: Color(0xFFD9A673),
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        onPressed: onTap,
        child: Text('$value'),
      ),
    );
  }
}
