import 'package:flutter/foundation.dart';

import '../../../data/repositories/usuarios_repository.dart';
import '../../../domain/models/usuario.dart';

/// Gestiona los datos y la creación de nuevas cuentas.
class RegistroViewModel extends ChangeNotifier {
  RegistroViewModel({required UsuariosRepository usuariosRepository})
    : _usuariosRepository = usuariosRepository;

  final UsuariosRepository _usuariosRepository;

  String _nombre = '';
  String _correo = '';
  String _confirmacionCorreo = '';
  bool _aceptaCondiciones = false;
  bool _registroCompletado = false;

  String? _mensajeError;

  String? get mensajeError => _mensajeError;

  bool get aceptaCondiciones => _aceptaCondiciones;

  bool get tieneCambios =>
      _nombre.isNotEmpty ||
      _correo.isNotEmpty ||
      _confirmacionCorreo.isNotEmpty ||
      _aceptaCondiciones;

  /// Actualiza el nombre completo.
  void cambiarNombre(String valor) {
    _nombre = valor;
    _mensajeError = null;
    notifyListeners();
  }

  /// Actualiza el correo electrónico.
  void cambiarCorreo(String valor) {
    _correo = valor;
    _mensajeError = null;
    notifyListeners();
  }

  /// Actualiza la confirmación del correo.
  void cambiarConfirmacionCorreo(String valor) {
    _confirmacionCorreo = valor;
    _mensajeError = null;
    notifyListeners();
  }

  /// Actualiza la aceptación de las condiciones.
  void cambiarAceptaCondiciones(bool valor) {
    _aceptaCondiciones = valor;
    _mensajeError = null;
    notifyListeners();
  }

  /// Comprueba que se haya introducido un nombre.
  String? validarNombre(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu nombre y apellidos.';
    }

    return null;
  }

  /// Comprueba el formato y la disponibilidad del correo.
  String? validarCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Introduce tu correo electrónico.';
    }

    final correoNormalizado = valor.trim().toLowerCase();

    final formatoCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!formatoCorreo.hasMatch(correoNormalizado)) {
      return 'Introduce un correo electrónico válido.';
    }

    if (_usuariosRepository.existeCorreo(correoNormalizado)) {
      return 'Este correo ya está registrado.';
    }

    return null;
  }

  /// Comprueba que ambos correos coincidan.
  String? validarConfirmacionCorreo(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Confirma tu correo electrónico.';
    }

    if (valor.trim().toLowerCase() != _correo.trim().toLowerCase()) {
      return 'Los correos electrónicos no coinciden.';
    }

    return null;
  }

  /// Comprueba que se hayan aceptado las condiciones.
  String? validarCondiciones(bool? valor) {
    if (valor != true) {
      return 'Debes aceptar las condiciones para registrarte.';
    }

    return null;
  }

  /// Restablece los campos, la casilla y los mensajes del formulario.
  void limpiar() {
    _nombre = '';
    _correo = '';
    _confirmacionCorreo = '';
    _aceptaCondiciones = false;
    _mensajeError = null;
    notifyListeners();
  }

  /// Registra al usuario si todos los datos son correctos.
  Usuario? registrar() {
    if (_registroCompletado) return null;
    // Comprobamos nuevamente los datos antes de crear la cuenta.
    final errorNombre = validarNombre(_nombre);
    final errorCorreo = validarCorreo(_correo);
    final errorConfirmacion = validarConfirmacionCorreo(_confirmacionCorreo);
    final errorCondiciones = validarCondiciones(_aceptaCondiciones);

    if (errorNombre != null ||
        errorCorreo != null ||
        errorConfirmacion != null ||
        errorCondiciones != null) {
      _mensajeError = 'Revisa los datos del formulario.';
      notifyListeners();
      return null;
    }

    // Solicitamos al repositorio la creación del usuario.
    final usuario = _usuariosRepository.agregarUsuario(
      nombre: _nombre,
      correo: _correo,
    );

    // Puede existir un duplicado si el correo se ha registrado
    // desde otra operación después de validar el formulario.
    if (usuario == null) {
      _mensajeError = 'Este correo ya está registrado.';
      notifyListeners();
      return null;
    }

    _mensajeError = null;
    _registroCompletado = true;

    return usuario;
  }
}
