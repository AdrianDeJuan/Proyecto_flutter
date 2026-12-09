import 'rutas.dart';

//Elimina la ultima barra para poder comparar con las rutas
String _normalizarPath(String path) {
  if (path.length > 1 && path.endsWith('/')) {
    return path.substring(0, path.length - 1);
  }
  return path;
}

/// Indica si una ubicación pertenece a una pantalla que requiere sesión.
bool requiereSesion(Uri ubicacion) {
  final path = _normalizarPath(ubicacion.path);
  //Guarda en una lista cada seccion de la ruta que intenta acceder se hace por si intenta acceder a una nueva reserva con un id
  final segmentos = ubicacion.pathSegments;
  //path == Rutas.misReservasAntigua ||
  if (path == Rutas.reservas || path == Rutas.perfil) {
    return true;
  }

  // Formulario y revisión: /espacios/:id/reservar[/revision].
  if ((segmentos.length == 3 || segmentos.length == 4) &&
      segmentos[0] == 'espacios' &&
      segmentos[2] == 'reservar' &&
      (segmentos.length == 3 || segmentos[3] == 'revision')) {
    return true;
  }

  // Detalle de una reserva propia.
  if (segmentos.length == 2 && segmentos[0] == 'reservas') {
    return true;
  }

  // Alias antiguo: /reservas/confirmacion/:id.
  if (segmentos.length == 3 &&
      segmentos[0] == 'reservas' &&
      segmentos[1] == 'confirmacion') {
    return true;
  }

  return false;
}

/// Comprueba que [destino] sea una ruta privada conocida de la aplicación.
/// No acepta URL externas, fragmentos ni rutas no contempladas.
bool esDestinoInternoPermitido(String? destino) {
  if (destino == null || destino.isEmpty) return false;

  final uri = Uri.tryParse(destino);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.hasFragment ||
      !uri.path.startsWith('/')) {
    return false;
  }

  final path = _normalizarPath(uri.path);
  final segmentos = uri.pathSegments;

  bool identificadorValido(String valor) {
    return RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(valor);
  }

  // path == Rutas.misReservasAntigua ||
  if ((path == Rutas.reservas || path == Rutas.perfil) &&
      uri.queryParameters.isEmpty) {
    return true;
  }

  // El lugar se transmite al formulario y a la revisión mediante ?lugarId=.
  final queryValida =
      uri.queryParameters.length == 1 &&
      identificadorValido(uri.queryParameters['lugarId'] ?? '');

  if (segmentos.length == 3 &&
      segmentos[0] == 'espacios' &&
      identificadorValido(segmentos[1]) &&
      segmentos[2] == 'reservar' &&
      queryValida) {
    return true;
  }

  if (segmentos.length == 4 &&
      segmentos[0] == 'espacios' &&
      identificadorValido(segmentos[1]) &&
      segmentos[2] == 'reservar' &&
      segmentos[3] == 'revision' &&
      queryValida) {
    return true;
  }

  if (segmentos.length == 2 &&
      segmentos[0] == 'reservas' &&
      identificadorValido(segmentos[1]) &&
      uri.queryParameters.isEmpty) {
    return true;
  }

  if (segmentos.length == 3 &&
      segmentos[0] == 'reservas' &&
      segmentos[1] == 'confirmacion' &&
      identificadorValido(segmentos[2]) &&
      uri.queryParameters.isEmpty) {
    return true;
  }

  return false;
}

/// Decide si el router debe enviar al acceso o recuperar el destino solicitado.
/// //Puede ser null porque igual no hay que redireccionar
String? redireccionSesion({
  required bool sesionActiva,
  required Uri ubicacion,
}) {
  final path = _normalizarPath(ubicacion.path);
  final estaEnAccesoORegistro = path == Rutas.acceso || path == Rutas.registro;

  //Redirecciona al usuario al login y si inicia sesion le permite ir a la ruta que puso, se queda como en espera
  if (!sesionActiva && requiereSesion(ubicacion)) {
    return Uri(
      //Lo envia a acceso
      path: Rutas.acceso,
      //Guarda el destino original si pasa acceso lo enviamos ahi
      queryParameters: {'from': ubicacion.toString()},
    ).toString();
  }

  // Una sesión ya iniciada no debe recuperar un destino antiguo al abrir
  // Acceso o Registro manualmente. El Login recupera el destino tras validar.
  if (sesionActiva && estaEnAccesoORegistro) {
    return Rutas.espacios;
  }

  return null;
}
