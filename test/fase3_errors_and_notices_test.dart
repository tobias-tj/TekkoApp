import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekko/components/common/tekko_top_notice.dart';
import 'package:tekko/components/common/tekko_top_notice_card.dart';
import 'package:tekko/features/core/errors/app_error_mapper.dart';
import 'package:tekko/features/core/errors/app_exception.dart';

DioException _httpError({
  required int statusCode,
  dynamic data,
  String path = 'https://api.internal.tekko.local:8443/api/v1/secret',
}) {
  final requestOptions = RequestOptions(path: path);
  return DioException(
    requestOptions: requestOptions,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: requestOptions,
      statusCode: statusCode,
      data: data,
    ),
  );
}

void main() {
  group('Fase 3 — AppErrorMapper (sanitización y códigos de error)', () {
    test('traduce códigos explícitos de TekkoBack a español claro', () {
      final emailExists = AppErrorMapper.fromError(
        _httpError(
          statusCode: 409,
          data: {
            'errorCode': 'EMAIL_ALREADY_EXISTS',
            'message': 'User email duplicate key constraint',
          },
        ),
      );
      expect(emailExists.kind, AppErrorKind.conflict);
      expect(emailExists.errorCode, 'EMAIL_ALREADY_EXISTS');
      expect(emailExists.userMessage, contains('correo'));
      expect(emailExists.userMessage, isNot(contains('duplicate')));

      final wrongPassword = AppErrorMapper.fromError(
        _httpError(
          statusCode: 401,
          data: {'errorCode': 'PASSWORD_NOT_FOUND'},
        ),
      );
      expect(wrongPassword.kind, AppErrorKind.validation);
      expect(wrongPassword.userMessage, contains('contraseña'));

      final bookMissing = AppErrorMapper.fromError(
        _httpError(
          statusCode: 404,
          data: {'errorCode': 'BOOK_NOT_FOUND'},
        ),
      );
      expect(bookMissing.kind, AppErrorKind.notFound);
      expect(bookMissing.userMessage, contains('cuento'));
    });

    test('jamás filtra SQL, rutas, URLs ni trazas en errores 500 o crudos', () {
      final sql500 = AppErrorMapper.fromError(
        _httpError(
          statusCode: 500,
          data: {
            'errorCode': 'DATABASE_ERROR',
            'message':
                'SELECT * FROM users WHERE id = 12; duplicate key value violates unique constraint "users_pkey" at /usr/src/app/repo.ts:44',
          },
        ),
      );
      expect(sql500.kind, AppErrorKind.service);
      expect(sql500.userMessage, AppErrorMapper.serviceUnavailableMessage);
      expect(sql500.toString(), isNot(contains('SELECT')));
      expect(sql500.toString(), isNot(contains('/usr/src')));
      expect(sql500.toString(), isNot(contains('tekko.local')));

      final rawException = AppErrorMapper.messageFrom(
        Exception(
          'SocketException: Connection refused (OS Error: ECONNREFUSED), address = 192.168.1.55, port = 3000',
        ),
        fallback: 'No pudimos conectar con Tekko.',
      );
      expect(rawException, 'No pudimos conectar con Tekko.');
      expect(rawException, isNot(contains('192.168')));
      expect(rawException, isNot(contains('Exception')));
    });

    test('decodifica respuestas de bytes (PDF fallido) sin TypeError', () {
      final bytesPayload = utf8.encode(
        jsonEncode({
          'errorCode': 'BOOK_NOT_FOUND',
          'message': 'PDF stream missing on disk C:\\server\\books\\99.pdf',
        }),
      );

      final mapped = AppErrorMapper.fromError(
        _httpError(statusCode: 404, data: bytesPayload),
      );

      expect(mapped.kind, AppErrorKind.notFound);
      expect(mapped.errorCode, 'BOOK_NOT_FOUND');
      expect(mapped.userMessage, isNot(contains('C:\\server')));
    });

    test('bloquea páginas HTML 502/504 y timeouts de red', () {
      final html502 = AppErrorMapper.fromError(
        _httpError(
          statusCode: 502,
          data: '<!DOCTYPE html><html><body>502 Bad Gateway nginx</body></html>',
        ),
      );
      expect(html502.kind, AppErrorKind.service);
      expect(html502.userMessage, AppErrorMapper.serviceUnavailableMessage);

      final timeout = AppErrorMapper.fromError(
        DioException(
          requestOptions: RequestOptions(path: '/tasks'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(timeout.isNetworkError, isTrue);
      expect(timeout.userMessage, AppErrorMapper.timeoutMessage);

      final socket = AppErrorMapper.fromError(
        const SocketException('Failed host lookup: api.example.com'),
      );
      expect(socket.isNetworkError, isTrue);
      expect(socket.userMessage, AppErrorMapper.networkMessage);
    });

    test('distingue 401 de sesión expirada frente a PIN incorrecto', () {
      final expiredSession = AppErrorMapper.fromError(
        _httpError(
          statusCode: 401,
          data: {'error': 'Token no válido'},
        ),
      );
      expect(expiredSession.isSessionExpired, isTrue);

      final wrongPin = AppErrorMapper.fromError(
        _httpError(statusCode: 401, data: {'message': 'Invalid PIN'}),
        isPinFlow: true,
      );
      expect(wrongPin.kind, AppErrorKind.validation);
      expect(wrongPin.userMessage, contains('PIN'));
    });
  });

  group('Fase 3 — TekkoTopNotice (avisos arriba, sin colas ni timers colgados)',
      () {
    tearDown(() {
      TekkoTopNotice.dismiss();
    });

    testWidgets(
        'muestra aviso superior dentro de SafeArea, deduplica repetidos y cierra sin timers pendientes',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: const MediaQueryData(
              size: Size(400, 840),
              padding: EdgeInsets.only(top: 44, bottom: 34),
            ),
            child: child!,
          ),
          home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          TekkoTopNotice.error(
                            context,
                            'Sin conexión con el servidor.',
                          );
                          // Llamada duplicada inmediata: debe deduplicarse
                          TekkoTopNotice.error(
                            context,
                            'Sin conexión con el servidor.',
                          );
                        },
                        child: const Text('Disparar error'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          TekkoTopNotice.success(
                            context,
                            '¡Actividad completada!',
                          );
                        },
                        child: const Text('Disparar éxito'),
                      ),
                    ],
                  ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Disparar error'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.byType(TekkoTopNoticeCard), findsOneWidget);
      expect(find.text('Sin conexión con el servidor.'), findsOneWidget);

      // Verifica que se renderiza en la zona superior (debajo del status bar de 44px)
      final cardTopLeft = tester.getTopLeft(find.byType(TekkoTopNoticeCard));
      expect(cardTopLeft.dy, greaterThanOrEqualTo(44.0));
      expect(cardTopLeft.dy, lessThan(140.0));

      // Un nuevo mensaje distinto reemplaza al anterior sin apilar dos tarjetas
      await tester.tap(find.text('Disparar éxito'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.byType(TekkoTopNoticeCard), findsOneWidget);
      expect(find.text('¡Actividad completada!'), findsOneWidget);
      expect(find.text('Sin conexión con el servidor.'), findsNothing);

      // Se cierra automáticamente al finalizar su ciclo de animación sin timers colgados
      await tester.pumpAndSettle(const Duration(seconds: 4));
      expect(find.byType(TekkoTopNoticeCard), findsNothing);
    });

    testWidgets('permite cerrar manualmente con el botón Cerrar aviso',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => TekkoTopNotice.warning(
                    context,
                    'Revisa tu conexión antes de continuar.',
                  ),
                  child: const Text('Mostrar aviso'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mostrar aviso'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(TekkoTopNoticeCard), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar aviso'));
      await tester.pump();
      expect(find.byType(TekkoTopNoticeCard), findsNothing);
    });
  });
}
