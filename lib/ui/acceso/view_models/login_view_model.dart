import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../core/view_models/sesion_view_model.dart';

/// Gestiona los datos y la operación de acceso.
class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required UsuariosRepository usuariosRepository,
    required SesionViewModel sesionViewModel,
    String nombreInicial = '',
    String correoInicial = '',
  }) : _usuariosRepository = usuariosRepository,
       _sesionViewModel = sesionViewModel,
       _nombre = nombreInicial,
       _correo = correoInicial,
       _nombreInicial = nombreInicial,
       _correoInicial = correoInicial;

  final UsuariosRepository _usuariosRepository;
  final SesionViewModel _sesionViewModel;

  String _nombre;
  String _correo;
  String _nombreInicial;
  String _correoInicial;

  String? _mensajeError;

  String? get mensajeError => _mensajeError;

  bool get tieneCambios =>
      _nombre != _nombreInicial || _correo != _correoInicial;

  /// Actualiza el nombre introducido.
  void cambiarNombre(String valor) {
    _nombre = valor.trimLeft();
    _mensajeError = null;
    notifyListeners();
  }

  /// Actualiza el correo introducido.
  void cambiarCorreo(String valor) {
    _correo = valor.trimLeft();
    _mensajeError = null;
    notifyListeners();
  }

  /// Comprueba que se haya introducido un nombre.
  String? validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu nombre.';
    }

    return null;
  }

  /// Comprueba que el correo tenga un formato válido.
  String? validarCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu correo electrónico.';
    }

    final formatoCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!formatoCorreo.hasMatch(valor.trim())) {
      return 'Introduce un correo electrónico válido.';
    }

    return null;
  }

  /// Restablece los campos y los mensajes del formulario.
  void limpiar() {
    _nombre = '';
    _correo = '';
    _nombreInicial = '';
    _correoInicial = '';
    _mensajeError = null;
    notifyListeners();
  }

  /// Comprueba los datos y, si son correctos, inicia la sesión.
  bool iniciarSesion() {
    final usuario = _usuariosRepository.validarAcceso(
      nombre: _nombre,
      correo: _correo,
    );

    if (usuario == null) {
      _mensajeError = 'Los datos de acceso no son correctos.';
      notifyListeners();
      return false;
    }

    _mensajeError = null;

    // Solo iniciamos la sesión después de validar los datos.
    _sesionViewModel.iniciarSesion(usuario);

    notifyListeners();
    return true;
  }

}
