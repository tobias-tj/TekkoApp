import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tekko/components/common/tekko_bottom_nav_bar.dart';

class NavigationAdminWrapper extends StatelessWidget {
  const NavigationAdminWrapper({super.key});

  static const List<TekkoNavDestination> _destinations = [
    TekkoNavDestination(
      route: '/adminHome',
      label: 'Inicio',
      icon: HugeIcons.strokeRoundedHome01,
    ),
    TekkoNavDestination(
      route: '/adminTask',
      label: 'Tareas',
      icon: HugeIcons.strokeRoundedMath,
    ),
    TekkoNavDestination(
      route: '/adminMaps',
      label: 'Mapas',
      icon: HugeIcons.strokeRoundedMapsGlobal01,
    ),
    TekkoNavDestination(
      route: '/adminBooks',
      label: 'Libros',
      icon: HugeIcons.strokeRoundedBookOpen02,
    ),
    TekkoNavDestination(
      route: '/adminHelp',
      label: 'Apoyo',
      icon: HugeIcons.strokeRoundedHealtcare,
    ),
    TekkoNavDestination(
      route: '/adminSettings',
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
