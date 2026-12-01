import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tekko/components/account/device_role_selector_sheet.dart';
import 'package:tekko/features/api/data/bloc/experience/experience_bloc.dart';
import 'package:tekko/features/api/data/datasources/experience_local_cache.dart';
import 'package:tekko/features/api/data/models/activity_kid_dto.dart';
import 'package:tekko/features/api/data/models/completion_result_dto.dart';
import 'package:tekko/features/api/data/models/device_registration_models.dart';
import 'package:tekko/features/api/data/models/experience_dto.dart';
import 'package:tekko/features/api/data/models/update_task_status_dto.dart';
import 'package:tekko/features/api/domain/repositories/kids_repository.dart';
import 'package:tekko/features/api/domain/usecases/get_experience.dart';
import 'package:tekko/features/api/domain/usecases/update_experience.dart';
import 'package:tekko/features/services/firebase_message.dart';
import 'package:tekko/styles/app_theme.dart';

class _FakeKidsRepository implements KidsRepository {
  int getCalls = 0;
  bool shouldThrow = false;
  ExperienceDto nextDto = const ExperienceDto(
    fullName: 'Lucas',
    exp: 35,
    level: 2,
    expNextlevel: 25,
    nextLevel: 3,
  );

  @override
  Future<ExperienceDto> getExperienceData(String token) async {
    getCalls++;
    if (shouldThrow) {
      throw Exception('Sin conexión');
    }
    return nextDto;
  }

  @override
  Future<List<ActivityKidDto>> getActivitiesByKid(
    String dateFilter,
    String token,
  ) async =>
      const [];

  @override
  Future<ActivityCompletionDto> updateActivity(
    int activityId,
    String token,
  ) async =>
      const ActivityCompletionDto();

  @override
  Future<void> updateExperienceData(String token, int newExp) async {}

  @override
  Future<TaskCompletionDto> updateTask(UpdateTaskStatusDto updateTask) async =>
      const TaskCompletionDto();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FirebaseMessageService.resetDeduplicationForTest();
  });

  group('Fase 4 — Caché de ExperienceBloc', () {
    test('evita lecturas duplicadas entre pestañas mientras la caché está vigente',
        () async {
      final repo = _FakeKidsRepository();
      final bloc = ExperienceBloc(
        getExperience: GetExperience(repo),
        updateExperience: UpdateExperience(repo),
        cacheTtl: const Duration(minutes: 3),
      );

      bloc.add(const FetchExperienceEvent('token-familia-a'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.getCalls, 1);
      expect(bloc.state, isA<ExperienceLoaded>());
      expect((bloc.state as ExperienceLoaded).experience.exp, 35);

      // Cambiar de pestaña dispara FetchExperienceEvent con caché vigente -> 0 lecturas nuevas
      bloc.add(const FetchExperienceEvent('token-familia-a'));
      bloc.add(const FetchExperienceEvent('token-familia-a'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.getCalls, 1);

      // Otra cuenta distinta sí invalida la caché en memoria y consulta
      bloc.add(const FetchExperienceEvent('token-familia-b'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(repo.getCalls, 2);

      await bloc.close();
    });

    test('aplica snapshot confirmado de acción y conserva dato sin conexión',
        () async {
      final repo = _FakeKidsRepository();
      final bloc = ExperienceBloc(
        getExperience: GetExperience(repo),
        updateExperience: UpdateExperience(repo),
      );

      const snapshot = ExperienceDto(
        fullName: 'Lucas',
        exp: 60,
        level: 3,
        expNextlevel: 40,
        nextLevel: 4,
      );

      bloc.add(
        const ApplyExperienceSnapshotEvent(
          snapshot,
          token: 'token-familia-a',
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(repo.getCalls, 0);
      expect((bloc.state as ExperienceLoaded).experience, snapshot);

      // Si luego cae la red durante un forceRefresh, se conserva el último estado
      repo.shouldThrow = true;
      bloc.add(
        const FetchExperienceEvent('token-familia-a', forceRefresh: true),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state, isA<ExperienceLoaded>());
      expect((bloc.state as ExperienceLoaded).experience.exp, 60);

      // Al cerrar sesión se limpia caché local y en memoria
      bloc.add(const ClearExperienceCacheEvent());
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bloc.state, isA<ExperienceInitial>());
      expect(
        await ExperienceLocalCache.readForToken('token-familia-a'),
        isNull,
      );

      await bloc.close();
    });
  });

  group('Fase 4 — Enrutamiento seguro y deduplicación de Push', () {
    test('permite solo destinos esperados y protege Modo Adulto en rol CHILD',
        () {
      expect(FirebaseMessageService.resolveAllowedPushPath('calendar'), '/calendar');
      expect(FirebaseMessageService.resolveAllowedPushPath('/tasks'), '/tasks');
      expect(FirebaseMessageService.resolveAllowedPushPath('adminHome'), '/adminHome');
      expect(FirebaseMessageService.resolveAllowedPushPath('adminTask'), '/adminTask');

      // Rutas arbitrarias o externas quedan bloqueadas
      expect(FirebaseMessageService.resolveAllowedPushPath('https://evil.com'), isNull);
      expect(FirebaseMessageService.resolveAllowedPushPath('/rutaDesconocida'), isNull);
      expect(FirebaseMessageService.resolveAllowedPushPath(''), isNull);

      // Si el dispositivo está marcado como del niño, nunca abre pantallas de adulto
      expect(
        FirebaseMessageService.resolveAuthorizedPushDestination(
          allowedPath: '/adminHome',
          deviceRole: TekkoDeviceRole.child,
        ),
        '/home',
      );
      expect(
        FirebaseMessageService.resolveAuthorizedPushDestination(
          allowedPath: '/adminTask',
          deviceRole: TekkoDeviceRole.parent,
        ),
        '/adminTask',
      );
      expect(
        FirebaseMessageService.resolveAuthorizedPushDestination(
          allowedPath: '/calendar',
          deviceRole: TekkoDeviceRole.child,
        ),
        '/calendar',
      );
    });

    test('deduplica eventos push por eventId', () {
      expect(FirebaseMessageService.markEventIfNew('activity_created_10'), isTrue);
      expect(FirebaseMessageService.markEventIfNew('activity_created_10'), isFalse);
      expect(FirebaseMessageService.markEventIfNew('activity_created_11'), isTrue);
    });
  });

  group('Fase 4 — Selector amigable de dispositivo', () {
    testWidgets('muestra las 3 opciones familiares y permite posponer',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showTekkoDeviceRoleSheet(context),
                  child: const Text('Abrir selector'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir selector'));
      await tester.pumpAndSettle();

      expect(find.text('¿Quién usará este dispositivo?'), findsOneWidget);
      expect(find.text('Teléfono o tablet del niño'), findsOneWidget);
      expect(find.text('Teléfono de mamá, papá o tutor'), findsOneWidget);
      expect(find.text('Teléfono compartido en familia'), findsOneWidget);

      await tester.ensureVisible(find.text('Decidir más tarde en Ajustes'));
      await tester.tap(find.text('Decidir más tarde en Ajustes'));
      await tester.pumpAndSettle();

      expect(find.text('¿Quién usará este dispositivo?'), findsNothing);
    });
  });
}
