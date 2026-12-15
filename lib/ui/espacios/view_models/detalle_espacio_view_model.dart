import 'package:flutter/foundation.dart';

import '../../../data/repositories/comentarios_repository.dart';
import '../../../data/repositories/disponibilidad_repository.dart';
import '../../../data/repositories/espacios_repository.dart';

import '../../../domain/models/comentario.dart';
import '../../../domain/models/disponibilidad_dia.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';
import '../../core/view_models/sesion_view_model.dart';

/// Prepara la información que se muestra en el detalle de un espacio.
class DetalleEspacioViewModel extends ChangeNotifier {
  DetalleEspacioViewModel({
    required String espacioId,
    required EspaciosRepository espaciosRepository,
    required ComentariosRepository comentariosRepository,
    required DisponibilidadRepository disponibilidadRepository,
    required SesionViewModel sesionViewModel,
  }) : _espacioId = espacioId,
       _espaciosRepository = espaciosRepository,
       _comentariosRepository = comentariosRepository,
       _disponibilidadRepository = disponibilidadRepository,
       _sesionViewModel = sesionViewModel {
    _sesionViewModel.addListener(_notificarCambioSesion);
  }

  final String _espacioId;
  final EspaciosRepository _espaciosRepository;
  final ComentariosRepository _comentariosRepository;
  final DisponibilidadRepository _disponibilidadRepository;
  final SesionViewModel _sesionViewModel;

  /// Indica si el usuario actual puede publicar opiniones.
  bool get puedePublicarComentario => _sesionViewModel.haySesion;

  /// Notifica cambios de sesión a la pantalla.
  void _notificarCambioSesion() {
    notifyListeners();
  }

  String? _lugarSeleccionadoId;
  final List<Comentario> _comentariosTemporales = [];

  // Información general del espacio.
  Espacio? get espacio => _espaciosRepository.obtenerPorId(_espacioId);

  // Lugares que pertenecen a este espacio.
  List<Lugar> get lugares => espacio?.lugares ?? const [];

  /// Identificador del lugar solicitado al abrir el detalle, si lo hay.
  String? get lugarSeleccionadoId => _lugarSeleccionadoId;

  /// Selecciona un lugar perteneciente al espacio actual.
  void seleccionarLugar(String lugarId) {
    final existe = lugares.any((lugar) => lugar.id == lugarId);

    if (!existe || _lugarSeleccionadoId == lugarId) return;

    _lugarSeleccionadoId = lugarId;
    notifyListeners();
  }

  // Los comentarios originales y temporales se muestran asociados al espacio.
  List<Comentario> get comentarios {
    final comentariosOriginales = _comentariosRepository.obtenerPorEspacio(
      _espacioId,
    );

    final resultado = [...comentariosOriginales, ..._comentariosTemporales];

    // Ordenamos las opiniones de más reciente a más antigua.
    resultado.sort((a, b) => b.fecha.compareTo(a.fecha));

    return List.unmodifiable(resultado);
  }

  /// Obtiene la disponibilidad de un lugar concreto.
  List<DisponibilidadDia> obtenerDisponibilidad(String lugarId) {
    // Comprobamos que el lugar pertenezca al espacio actual.
    final existe = lugares.any((lugar) => lugar.id == lugarId);

    if (!existe) return const [];

    return _disponibilidadRepository.obtenerSieteDias(lugarId);
  }

  /// Calcula la media de todas las opiniones que se muestran.
  double? get puntuacionMedia {
    final opiniones = comentarios;

    if (opiniones.isEmpty) return null;

    final suma = opiniones.fold<int>(
      0,
      (total, comentario) => total + comentario.puntuacion,
    );

    return suma / opiniones.length;
  }

  /// Número total de opiniones del espacio.
  int get numeroOpiniones => comentarios.length;

  /// Añade una opinión temporal durante la visita al detalle.
  void agregarComentario({required String texto, required int puntuacion}) {
    final espacioActual = espacio;
    final textoLimpio = texto.trim();
    final autor = _sesionViewModel.usuarioActual;

    if (autor == null ||
        espacioActual == null ||
        textoLimpio.isEmpty ||
        puntuacion < 1 ||
        puntuacion > 5) {
      return;
    }

    final comentario = Comentario(
      id: 'co_${DateTime.now().microsecondsSinceEpoch}',
      espacioId: espacioActual.id,
      autor: autor,
      puntuacion: puntuacion,
      texto: textoLimpio,
      fecha: DateTime.now(),
    );

    // Guardamos la opinión únicamente en este ViewModel.
    _comentariosTemporales.add(comentario);

    notifyListeners();
  }

  @override
  void dispose() {
    _sesionViewModel.removeListener(_notificarCambioSesion);
    super.dispose();
  }
}
