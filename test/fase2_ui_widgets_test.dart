import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tekko/components/common/tekko_bottom_nav_bar.dart';
import 'package:tekko/components/common/tekko_empty_state.dart';
import 'package:tekko/components/common/tekko_kid_scenery_background.dart';
import 'package:tekko/components/home/kid_category_card.dart';
import 'package:tekko/components/home/kid_experience_capsule.dart';
import 'package:tekko/components/maps/map_destination_selector.dart';
import 'package:tekko/components/words/pictogram_word_card.dart';
import 'package:tekko/features/services/favorites_services.dart';
import 'package:tekko/styles/app_theme.dart';

Widget _wrapWithTheme(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: Scaffold(body: child),
  );
}

void main() {
  group('Componentes base y navegación Tekko 2.0', () {
    testWidgets('TekkoBottomNavBar muestra etiquetas y navega a otro destino',
        (tester) async {
      String? selectedRoute;
      const destinations = [
        TekkoNavDestination(
          route: '/home',
          label: 'Inicio',
          icon: Icons.home_rounded,
        ),
        TekkoNavDestination(
          route: '/calendar',
          label: 'Agenda',
          icon: Icons.calendar_today_rounded,
        ),
        TekkoNavDestination(
          route: '/favorites',
          label: 'Favoritos',
          icon: Icons.favorite_rounded,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            bottomNavigationBar: TekkoBottomNavBar(
              destinations: destinations,
              currentPath: '/home',
              onRouteSelected: (route) => selectedRoute = route,
            ),
          ),
        ),
      );

      expect(find.text('Inicio'), findsOneWidget);
      expect(find.text('Agenda'), findsOneWidget);
      expect(find.text('Favoritos'), findsOneWidget);

      // Tocar destino actual no dispara navegación redundante
      await tester.tap(find.text('Inicio'));
      await tester.pump();
      expect(selectedRoute, isNull);

      // Tocar otro destino dispara la ruta esperada
      await tester.tap(find.text('Favoritos'));
      await tester.pump();
      expect(selectedRoute, '/favorites');
    });

    testWidgets('TekkoEmptyState muestra mensaje y acción útil de salida',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithTheme(
          TekkoEmptyState(
            icon: Icons.favorite_border_rounded,
            title: 'Aún no tienes palabras favoritas',
            message: 'Guarda tus pictogramas más usados.',
            actionLabel: 'Ir a Pictogramas',
            onAction: () => tapped = true,
          ),
        ),
      );

      expect(find.text('Aún no tienes palabras favoritas'), findsOneWidget);
      expect(find.text('Ir a Pictogramas'), findsOneWidget);

      await tester.tap(find.text('Ir a Pictogramas'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });

  group('Comunicación y Mapas familiares', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
        'PictogramWordCard separa reproducción de audio y botón de favorito',
        (tester) async {
      final playedSounds = <String>[];
      final favoriteChanges = <bool>[];

      await tester.pumpWidget(
        _wrapWithTheme(
          SizedBox(
            width: 200,
            height: 210,
            child: PictogramWordCard(
              wordId: 101,
              imagePath: 'assets/images/iconProfile.png',
              title: 'Hola',
              soundPath: 'sounds/conversacion/hola.mp3',
              isFavorite: false,
              onPlaySound: playedSounds.add,
              onFavoriteChanged: favoriteChanges.add,
            ),
          ),
        ),
      );

      // Tocar el corazón cambia favorito sin reproducir audio
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();

      expect(playedSounds, isEmpty);
      expect(favoriteChanges, [true]);
      expect(await FavoritesService.isFavorite(101), isTrue);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      // Tocar el cuerpo de la tarjeta reproduce el audio sin quitar favorito
      await tester.tap(find.text('Hola'));
      await tester.pump(const Duration(milliseconds: 500));

      expect(playedSounds, ['sounds/conversacion/hola.mp3']);
      expect(await FavoritesService.isFavorite(101), isTrue);
    });

    testWidgets('MapDestinationSelector muestra los 4 destinos completos',
        (tester) async {
      String selected = 'Hogar';

      await tester.pumpWidget(
        _wrapWithTheme(
          StatefulBuilder(
            builder: (context, setState) {
              return MapDestinationSelector(
                selectedType: selected,
                configuredTypes: const {'Hogar', 'Escuela'},
                onSelected: (next) => setState(() => selected = next),
              );
            },
          ),
        ),
      );

      expect(find.text('Hogar'), findsOneWidget);
      expect(find.text('Trabajo Papá'), findsOneWidget);
      expect(find.text('Trabajo Mamá'), findsOneWidget);
      expect(find.text('Escuela'), findsOneWidget);

      await tester.tap(find.text('Trabajo Mamá'));
      await tester.pump();
      expect(selected, 'Trabajo Mamá');
    });

    testWidgets(
        'KidExperienceCapsule muestra nivel, estrellitas XP y mensaje tierno de avance',
        (tester) async {
      await tester.pumpWidget(
        _wrapWithTheme(
          const TekkoKidSceneryBackground(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: KidExperienceCapsule(
                level: 2,
                currentExp: 25,
                expNextLevel: 15,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Nivel 2'), findsOneWidget);
      expect(find.text('25 XP'), findsOneWidget);
      expect(
        find.text('Faltan 15 estrellitas para Nivel 3'),
        findsOneWidget,
      );
    });

    testWidgets('KidCategoryCard muestra insignia táctil cuando está bloqueada',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        _wrapWithTheme(
          SizedBox(
            width: 180,
            height: 180,
            child: KidCategoryCard(
              id: 3,
              imagePath: 'assets/images/iconProfile.png',
              title: 'Emociones',
              requiredLevel: 4,
              isLocked: true,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Emociones'), findsOneWidget);
      expect(find.text('Niv. 4'), findsOneWidget);

      await tester.tap(find.text('Emociones'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(tapped, isTrue);
    });
  });
}
