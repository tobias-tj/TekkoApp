import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tekko/data/list_item_word.dart';
import 'package:tekko/features/core/utils/format_date.dart';
import 'package:tekko/features/core/utils/storage_utils.dart';
import 'package:tekko/features/services/favorites_services.dart';
import 'package:tekko/screens/games/emoji_memory_state.dart';
import 'package:tekko/utils/get_operation_symbol.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
    await initializeDateFormatting('es_PY');
  });

  group('Persistencia local y almacenamiento seguro de sesión', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
    });

    test('StorageUtils guarda token en almacenamiento seguro (no en SharedPreferences)', () async {
      await StorageUtils.setString('token', 'jwt-test-token');
      await StorageUtils.setInt('activity_counter', 2);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('token'), isNull);
      expect(await StorageUtils.getString('token'), 'jwt-test-token');
      expect(await StorageUtils.getInt('activity_counter'), 2);

      await StorageUtils.clearStorage();
      expect(await StorageUtils.getString('token'), isNull);
      expect(await StorageUtils.getInt('activity_counter'), isNull);
    });

    test('StorageUtils migra token legado de SharedPreferences a seguro y lo limpia', () async {
      SharedPreferences.setMockInitialValues({'token': 'legacy-jwt-token'});
      FlutterSecureStorage.setMockInitialValues({});

      final migrated = await StorageUtils.getString('token');
      expect(migrated, 'legacy-jwt-token');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('token'), isNull);
      expect(await StorageUtils.getString('token'), 'legacy-jwt-token');
    });

    test('FavoritesService agrega, consulta y elimina favoritos', () async {
      await FavoritesService.addFavorite(1);
      await FavoritesService.addFavorite(5);

      expect(await FavoritesService.isFavorite(1), isTrue);
      expect(await FavoritesService.getFavorites(), containsAll([1, 5]));

      await FavoritesService.removeFavorite(1);
      expect(await FavoritesService.isFavorite(1), isFalse);
      await FavoritesService.removeFavorite(5);
    });
  });

  group('Formato de fechas e intl (es / es_PY)', () {
    test('formatDateRange formatea rangos en el mismo día y distintos días', () {
      final start = DateTime(2026, 4, 12, 14, 30);
      final endSameDay = DateTime(2026, 4, 12, 18, 0);
      final endNextDay = DateTime(2026, 4, 13, 10, 0);

      expect(formatDateRange(start, endSameDay), contains('14:30 - 18:00'));
      expect(formatDateRange(start, endNextDay), contains('10:00'));
    });

    test('formatDatePretty formatea en variante es_PY y maneja entradas inválidas', () {
      final formatted = formatDatePretty('12/04/2026, 14:30');
      expect(formatted, contains('14:30'));
      expect(formatDatePretty('no-es-fecha'), 'no-es-fecha');
    });

    test('formatDateTimePretty incluye hora formateada', () {
      final formatted = formatDateTimePretty(DateTime(2026, 8, 30, 9, 5));
      expect(formatted, contains('09:05'));
    });
  });

  group('Experiencia infantil (catálogo, memoria y tareas)', () {
    test('Catálogo de pictogramas tiene rutas de imagen y audio válidas', () {
      expect(ItemWordData.itemWord, isNotEmpty);
      for (final category in ItemWordData.itemWord) {
        expect(category.listItemWord, isNotEmpty);
        for (final word in category.listItemWord) {
          expect(word.imagePath, startsWith('assets/images/'));
          expect(word.soundPath, startsWith('sounds/'));
        }
      }
    });

    test('EmojiMemoryState detecta pares e incrementa puntaje', () {
      final state = EmojiMemoryState.initial;
      expect(state.cardLayout.length, 16);

      final first = state.cardLayout.first;
      final pair = state.cardLayout.firstWhere(
        (c) => c.emoji == first.emoji && c.id != first.id,
      );

      final afterSelect = state.selectCard(first).selectCard(pair);
      expect(afterSelect.canSelect, isFalse);

      final afterMatch = afterSelect.clearSelectionAndCheckMatch();
      expect(afterMatch.score, 10);
      expect(afterMatch.completedCards.length, 2);
    });

    test('getOperationSymbol mapea las operaciones matemáticas', () {
      expect(getOperationSymbol('suma'), '+');
      expect(getOperationSymbol('resta'), '-');
      expect(getOperationSymbol('multiplicacion'), '×');
      expect(getOperationSymbol('division'), '÷');
    });
  });
}
