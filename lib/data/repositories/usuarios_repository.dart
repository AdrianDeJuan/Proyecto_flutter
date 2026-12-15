import '../models/usuario_dto.dart';
import '../services/datos_simulados_service.dart';
import '../../domain/models/usuario.dart';

/// Consulta y gestiona los usuarios de la aplicación.
class UsuariosRepository {
  UsuariosRepository({required DatosSimuladosService service}) {
    final usuariosDto = service.leerUsuarios();

    // Comprobamos identificadores únicos y datos básicos.
    final identificadores = <String>{};

    for (final usuario in usuariosDto) {
      if (usuario.id.trim().isEmpty || !identificadores.add(usuario.id)) {
        throw StateError('Hay un identificador de usuario vacío o duplicado.');
      }

      if (usuario.nombre.trim().isEmpty || usuario.correo.trim().isEmpty) {
        throw FormatException(
          'Los datos del usuario ${usuario.id} están incompletos.',
        );
      }
    }

    // Creamos una lista modificable de modelos de dominio.
    _usuarios = usuariosDto.map(_aDominio).toList();
  }

  // Lista privada de usuarios.
  // El repositorio es el único responsable de modificarla.
  late final List<Usuario> _usuarios;

  /// Busca un usuario por su identificador.
  Usuario? obtenerPorId(String id) {
    for (final usuario in _usuarios) {
      if (usuario.id == id) return usuario;
    }

    return null;
  }

  /// Comprueba si el correo ya pertenece a un usuario.
  bool existeCorreo(String correo) {
    final correoNormalizado = correo.trim().toLowerCase();

    return _usuarios.any(
      (usuario) => usuario.correo.trim().toLowerCase() == correoNormalizado,
    );
  }

  /// Comprueba que nombre y correo correspondan al mismo usuario.
  Usuario? validarAcceso({required String nombre, required String correo}) {
    final nombreNormalizado = nombre.trim();
    final correoNormalizado = correo.trim().toLowerCase();

    for (final usuario in _usuarios) {
      final coincideNombre = usuario.nombre.trim() == nombreNormalizado;

      final coincideCorreo =
          usuario.correo.trim().toLowerCase() == correoNormalizado;

      if (coincideNombre && coincideCorreo) {
        return usuario;
      }
    }

    return null;
  }

  /// Añade un usuario nuevo.
  /// Devuelve null si el correo ya está registrado.
  Usuario? agregarUsuario({required String nombre, required String correo}) {
    final nombreNormalizado = nombre.trim();
    final correoNormalizado = correo.trim().toLowerCase();

    if (nombreNormalizado.isEmpty || correoNormalizado.isEmpty) {
      throw ArgumentError('El nombre y el correo no pueden estar vacíos.');
    }

    // Evitamos duplicar una cuenta.
    if (existeCorreo(correoNormalizado)) {
      return null;
    }

    final nuevoUsuario = Usuario(
      id: _generarIdUsuario(),
      nombre: nombreNormalizado,
      correo: correoNormalizado,
    );

    _usuarios.add(nuevoUsuario);

    return nuevoUsuario;
  }

  /// Genera un identificador que no esté utilizado.
  String _generarIdUsuario() {
    var numero = 1;

    while (_usuarios.any((usuario) => usuario.id == 'u$numero')) {
      numero++;
    }

    return 'u$numero';
  }

  /// Devuelve el usuario de demostración.
  Usuario obtenerUsuarioDemo() {
    final usuario = obtenerPorId('u1');

    if (usuario == null) {
      throw StateError('No se encuentra el usuario de demostración u1.');
    }

    return usuario;
  }

  /// Convierte un UsuarioDto en un Usuario de dominio.
  static Usuario _aDominio(UsuarioDto dto) {
    return Usuario(id: dto.id, nombre: dto.nombre, correo: dto.correo);
  }
}
