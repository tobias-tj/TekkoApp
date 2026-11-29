import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_bottom_nav_bar.dart';

class NavigationWrapper extends StatelessWidget {
  const NavigationWrapper({super.key});

  static const List<TekkoNavDestination> _destinations = [
    TekkoNavDestination(
      route: '/home',
      label: 'Inicio',
      icon: HugeIcons.strokeRoundedHome01,
    ),
    TekkoNavDestination(
      route: '/calendar',
      label: 'Agenda',
      icon: HugeIcons.strokeRoundedCalendarFavorite02,
    ),
    TekkoNavDestination(
      route: '/mapsInformation',
      label: 'Mapas',
      icon: HugeIcons.strokeRoundedMapsGlobal01,
    ),
    TekkoNavDestination(
      route: '/kidBooks',
      label: 'Cuentos',
      icon: HugeIcons.strokeRoundedBookOpen02,
    ),
    TekkoNavDestination(
      route: '/favorites',
      label: 'Favoritos',
      icon: HugeIcons.strokeRoundedFavourite,
    ),
    TekkoNavDestination(
      route: '/settings',
      label: 'Ajustes',
      icon: HugeIcons.strokeRoundedSettings01,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    return TekkoBottomNavBar(
      destinations: _destinations,
      currentPath: currentPath,
      onRouteSelected: (route) => context.go(route),
    );
  }
}
