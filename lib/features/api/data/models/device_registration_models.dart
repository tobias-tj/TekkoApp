enum TekkoDeviceRole {
  child('CHILD', 'Teléfono o tablet del niño', 'Recibe avisos cuando hay nuevas actividades o juegos.'),
  parent('PARENT', 'Teléfono de mamá, papá o tutor', 'Entra al panel familiar y avisa al completar metas.'),
  shared('SHARED', 'Teléfono compartido en familia', 'Pensado para compartir en casa entre adultos y niños.');

  final String apiValue;
  final String title;
  final String description;

  const TekkoDeviceRole(this.apiValue, this.title, this.description);

  bool get isParentDevice => this == TekkoDeviceRole.parent;
  bool get isChildDevice => this == TekkoDeviceRole.child;

  static TekkoDeviceRole? fromApi(String? raw) {
    if (raw == null) return null;
    final upper = raw.trim().toUpperCase();
    for (final role in TekkoDeviceRole.values) {
      if (role.apiValue == upper) return role;
    }
    return null;
  }
}

class DeviceNotificationPreferences {
  final TekkoDeviceRole deviceRole;
  final bool notifyTasks;
  final bool notifyActivities;
  final bool notifyCompletions;

  const DeviceNotificationPreferences({
    required this.deviceRole,
    required this.notifyTasks,
    required this.notifyActivities,
    required this.notifyCompletions,
  });

  factory DeviceNotificationPreferences.defaultsForRole(TekkoDeviceRole role) {
    switch (role) {
      case TekkoDeviceRole.child:
        return const DeviceNotificationPreferences(
          deviceRole: TekkoDeviceRole.child,
          notifyTasks: true,
          notifyActivities: true,
          notifyCompletions: false,
        );
      case TekkoDeviceRole.parent:
        return const DeviceNotificationPreferences(
          deviceRole: TekkoDeviceRole.parent,
          notifyTasks: false,
          notifyActivities: false,
          notifyCompletions: true,
        );
      case TekkoDeviceRole.shared:
        return const DeviceNotificationPreferences(
          deviceRole: TekkoDeviceRole.shared,
          notifyTasks: true,
          notifyActivities: true,
          notifyCompletions: true,
        );
    }
  }

  DeviceNotificationPreferences copyWith({
    TekkoDeviceRole? deviceRole,
    bool? notifyTasks,
    bool? notifyActivities,
    bool? notifyCompletions,
  }) {
    return DeviceNotificationPreferences(
      deviceRole: deviceRole ?? this.deviceRole,
      notifyTasks: notifyTasks ?? this.notifyTasks,
      notifyActivities: notifyActivities ?? this.notifyActivities,
      notifyCompletions: notifyCompletions ?? this.notifyCompletions,
    );
  }

  Map<String, dynamic> toJson() => {
        'deviceRole': deviceRole.apiValue,
        'notifyTasks': notifyTasks,
        'notifyActivities': notifyActivities,
        'notifyCompletions': notifyCompletions,
      };

  factory DeviceNotificationPreferences.fromJson(Map<String, dynamic> json) {
    final role = TekkoDeviceRole.fromApi(json['deviceRole']?.toString()) ??
        TekkoDeviceRole.shared;
    final defaults = DeviceNotificationPreferences.defaultsForRole(role);
    return DeviceNotificationPreferences(
      deviceRole: role,
      notifyTasks: json['notifyTasks'] is bool
          ? json['notifyTasks'] as bool
          : defaults.notifyTasks,
      notifyActivities: json['notifyActivities'] is bool
          ? json['notifyActivities'] as bool
          : defaults.notifyActivities,
      notifyCompletions: json['notifyCompletions'] is bool
          ? json['notifyCompletions'] as bool
          : defaults.notifyCompletions,
    );
  }
}
