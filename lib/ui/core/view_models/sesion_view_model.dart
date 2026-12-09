import 'package:flutter/foundation.dart';

import '../../../domain/models/usuario.dart';

/// Mantiene al usuario que ha iniciado sesión.
class SesionViewModel extends ChangeNotifier {
  Usuario? _usuarioActual;

  /// Usuario que tiene la sesión iniciada.
  Usuario? get usuarioActual => _usuarioActual;

  /// Indica si existe una sesión activa.
  bool get haySesion => _usuarioActual != null;

  /// Guarda el usuario después de validar correctamente sus datos.
  void iniciarSesion(Usuario usuario) {
    _usuarioActual = usuario;
    notifyListeners();
  }

  /// Elimina al usuario de la sesión.
  void cerrarSesion() {
    if (_usuarioActual == null) return;

    _usuarioActual = null;
    notifyListeners();
  }
}
