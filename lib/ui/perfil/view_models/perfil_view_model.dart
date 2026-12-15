import 'package:flutter/foundation.dart';

import '../../../domain/models/usuario.dart';
import '../../core/view_models/sesion_view_model.dart';

/// Gestiona la información del perfil del usuario actual.
class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel({required SesionViewModel sesionViewModel})
    : _sesionViewModel = sesionViewModel {
    _sesionViewModel.addListener(_notificarCambioSesion);
  }

  final SesionViewModel _sesionViewModel;

  /// Usuario actual, o null cuando no hay sesión.
  Usuario? get usuario => _sesionViewModel.usuarioActual;

  /// Cierra la sesión del usuario actual.
  void cerrarSesion() {
    _sesionViewModel.cerrarSesion();
  }

  /// Comunica los cambios de sesión a la pantalla.
  void _notificarCambioSesion() {
    notifyListeners();
  }

  @override
  void dispose() {
    _sesionViewModel.removeListener(_notificarCambioSesion);
    super.dispose();
  }
}
