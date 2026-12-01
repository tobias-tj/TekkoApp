enum AppErrorKind {
  network,
  session,
  permission,
  validation,
  conflict,
  notFound,
  service,
  unknown,
}

/// Excepción tipada y segura para toda la aplicación.
/// Su representación en texto (`toString`) devuelve únicamente un mensaje
/// amigable en español apto para mostrarse al usuario, nunca trazas ni detalles crudos.
class AppException implements Exception {
  final AppErrorKind kind;
  final String userMessage;
  final String? errorCode;
  final int? statusCode;

  const AppException({
    required this.kind,
    required this.userMessage,
    this.errorCode,
    this.statusCode,
  });

  bool get isSessionExpired => kind == AppErrorKind.session;
  bool get isNetworkError => kind == AppErrorKind.network;

  @override
  String toString() => userMessage;
}
