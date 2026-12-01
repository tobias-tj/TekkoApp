import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tekko/screens/accounts/create_account_step.dart';
import 'package:tekko/styles/app_theme.dart';

void main() {
  testWidgets(
    'Registration requires valid profile fields and the adult answer',
    (tester) async {
      ChildAccountDraft? draft;
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const CreateAccountStep()),
          GoRoute(
            path: '/register',
            name: 'register',
            builder: (_, state) {
              draft = state.extra as ChildAccountDraft;
              return const Scaffold(body: Text('Registro habilitado'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(routerConfig: router, theme: AppTheme.lightTheme),
      );

      final field = find.byType(TextField);
      final next = find.text('Continuar');
      await tester.drag(find.text('¿Cómo te llamas?'), const Offset(-400, 0));
      await tester.enterText(field, '   ');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Escribe el nombre para continuar.'), findsOneWidget);

      await tester.enterText(field, '  Ana María  ');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('¿Cuántos años tienes?'), findsOneWidget);

      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Escribe la edad para continuar.'), findsOneWidget);
      await tester.enterText(field, '18');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(
        find.text('Ingresa una edad en años, del 0 al 17.'),
        findsOneWidget,
      );
      await tester.enterText(field, '7');
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Ahora le toca a un adulto'), findsOneWidget);

      int correctAnswer() {
        final operation = RegExp(r'¿Cuánto es (\d+) ([+x-]) (\d+)\?');
        final question = tester.widget<Text>(find.textContaining('¿Cuánto es'));
        final match = operation.firstMatch(question.data!)!;
        final first = int.parse(match[1]!);
        final second = int.parse(match[3]!);
        return switch (match[2]) {
          '+' => first + second,
          '-' => first - second,
          _ => first * second,
        };
      }

      Finder answer(int number) =>
          find.widgetWithText(OutlinedButton, '$number');
      final correct = correctAnswer();
      final wrong = find.byWidgetPredicate((widget) {
        return widget is OutlinedButton &&
            widget.child is Text &&
            (widget.child! as Text).data != '$correct';
      });
      await tester.tap(wrong.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Esa respuesta no coincide'), findsOneWidget);
      expect(draft, isNull);

      await tester.tap(answer(correctAnswer()));
      await tester.pumpAndSettle();
      expect(find.text('Registro habilitado'), findsOneWidget);
      expect(draft, (name: 'Ana María', age: 7));
    },
  );
}
