/// Direcciones principales de la aplicación.
///
/// Mantenerlas aquí evita repetir cadenas de rutas en pantallas y router.
abstract final class Rutas {
  static const acceso = '/acceso';
  static const registro = '/registro';
  static const espacios = '/espacios';
  static const reservas = '/reservas';
  static const perfil = '/perfil';

  // Direcciones antiguas que se conservan como alias.
  // static const misReservasAntigua = '/mis-reservas';
  // static const confirmacionAntigua = '/reservas/confirmacion/:reservaId';

  static String espacio(String id) => '$espacios/$id';

  static String espacioConLugar(String espacioId, String lugarId) {
    return _conParametro(espacio(espacioId), 'lugarId', lugarId);
  }

  static String formularioReserva(String espacioId, {String? lugarId}) {
    final ruta = '${espacio(espacioId)}/reservar';
    return lugarId == null ? ruta : _conParametro(ruta, 'lugarId', lugarId);
  }

  static String revisionReserva(String espacioId, {String? lugarId}) {
    final ruta = '${formularioReserva(espacioId)}/revision';
    return lugarId == null ? ruta : _conParametro(ruta, 'lugarId', lugarId);
  }

  static String reserva(String id) => '$reservas/$id';

  static String accesoConDatos({
    String? desde,
    String? nombre,
    String? correo,
    bool cuentaCreada = false,
  }) {
    final parametros = <String, String>{
      if (desde != null && desde.isNotEmpty) 'from': desde,
      if (nombre != null && nombre.isNotEmpty) 'nombre': nombre,
      if (correo != null && correo.isNotEmpty) 'correo': correo,
      if (cuentaCreada) 'cuentaCreada': '1',
    };

    return Uri(
      path: acceso,
      queryParameters: parametros.isEmpty ? null : parametros,
    ).toString();
  }

  static String registroConDestino(String? desde) {
    return Uri(
      path: registro,
      queryParameters: desde == null || desde.isEmpty ? null : {'from': desde},
    ).toString();
  }

  static String _conParametro(String ruta, String clave, String valor) {
    return Uri(path: ruta, queryParameters: {clave: valor}).toString();
  }
}
