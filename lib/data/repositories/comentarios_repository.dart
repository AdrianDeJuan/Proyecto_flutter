import '../services/datos_simulados_service.dart';
import '../../domain/models/comentario.dart';
import 'espacios_repository.dart';
import 'usuarios_repository.dart';

/// Obtiene los comentarios originales, resuelve sus autores
/// y calcula sus valoraciones.
///
/// Las opiniones que el usuario añade durante una visita al detalle
/// se mantienen en el ViewModel y no modifican este repositorio.
class ComentariosRepository {
  ComentariosRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
  }) {
    final comentariosDto = service.leerComentarios();
    final identificadores = <String>{};

    final comentariosConvertidos = comentariosDto.map((dto) {
      if (dto.id.trim().isEmpty || !identificadores.add(dto.id)) {
        throw StateError(
          'Hay un identificador de comentario vacío o duplicado.',
        );
      }

      if (espaciosRepository.obtenerPorId(dto.espacioId) == null) {
        throw StateError(
          'No existe el espacio ${dto.espacioId} '
          'del comentario ${dto.id}.',
        );
      }

      final autor = usuariosRepository.obtenerPorId(dto.autorId);
      if (autor == null) {
        throw StateError(
          'No existe el autor ${dto.autorId} del comentario ${dto.id}.',
        );
      }

      if (dto.puntuacion < 1 || dto.puntuacion > 5) {
        throw FormatException(
          'La puntuación de ${dto.id} debe estar entre 1 y 5.',
        );
      }

      if (dto.texto.trim().isEmpty) {
        throw FormatException('El comentario ${dto.id} no contiene texto.');
      }

      final fecha = DateTime.tryParse(dto.fechaIso);
      if (fecha == null) {
        throw FormatException(
          'La fecha del comentario ${dto.id} no es válida.',
        );
      }

      return Comentario(
        id: dto.id,
        espacioId: dto.espacioId,
        autor: autor,
        puntuacion: dto.puntuacion,
        texto: dto.texto,
        fecha: fecha,
      );
    }).toList();

    // Los comentarios originales no se modifican desde este repositorio.
    _comentarios = List.unmodifiable(comentariosConvertidos);
  }

  late final List<Comentario> _comentarios;

  /// Devuelve los comentarios originales de un espacio,
  /// ordenados del más reciente al más antiguo.
  List<Comentario> obtenerPorEspacio(String espacioId) {
    final resultado = _comentarios
        .where((comentario) => comentario.espacioId == espacioId)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return List.unmodifiable(resultado);
  }

  /// Calcula la puntuación media de los comentarios originales.
  /// Devuelve null cuando todavía no hay comentarios.
  double? obtenerMedia(String espacioId) {
    final comentarios = obtenerPorEspacio(espacioId);
    if (comentarios.isEmpty) return null;

    final suma = comentarios.fold<int>(
      0,
      (total, comentario) => total + comentario.puntuacion,
    );

    return suma / comentarios.length;
  }
}
