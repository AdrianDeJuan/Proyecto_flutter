import '../services/datos_simulados_service.dart';
import '../../domain/models/disponibilidad_dia.dart';
import '../../domain/models/franja_disponibilidad.dart';
import 'espacios_repository.dart';

/// Obtiene, valida y mantiene la disponibilidad en memoria de cada lugar.
class DisponibilidadRepository {
  DisponibilidadRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espaciosRepository,
  }) {
    final disponibilidadDto = service.leerDisponibilidad();
    final diasRegistrados = <String>{};

    for (final dto in disponibilidadDto) {
      if (dto.lugarId.trim().isEmpty ||
          espaciosRepository.obtenerLugarPorId(dto.lugarId) == null) {
        throw StateError(
          'No existe el lugar ${dto.lugarId} de la disponibilidad.',
        );
      }

      final fecha = DateTime.tryParse(dto.fechaIso);
      if (fecha == null) {
        throw FormatException(
          'La fecha de disponibilidad del lugar ${dto.lugarId} no es válida.',
        );
      }

      final claveDia = _crearClaveDia(dto.lugarId, fecha);
      if (!diasRegistrados.add(claveDia)) {
        throw StateError('Hay una disponibilidad duplicada para $claveDia.');
      }

      final franjas = dto.franjas.map((franjaDto) {
        final inicio = DateTime.tryParse(franjaDto.inicioIso);
        final fin = DateTime.tryParse(franjaDto.finIso);

        if (inicio == null || fin == null) {
          throw FormatException(
            'Una franja del lugar ${dto.lugarId} contiene una fecha no válida.',
          );
        }

        if (!fin.isAfter(inicio)) {
          throw FormatException(
            'Una franja del lugar ${dto.lugarId} termina antes de empezar.',
          );
        }

        if (!_mismaFecha(inicio, fecha) || !_mismaFecha(fin, fecha)) {
          throw FormatException(
            'Las franjas del día ${_formatearFecha(fecha)} deben pertenecer '
            'a la misma fecha de disponibilidad.',
          );
        }

        return FranjaDisponibilidad(
          inicio: inicio,
          fin: fin,
          disponible: franjaDto.disponible,
        );
      }).toList()..sort((a, b) => a.inicio.compareTo(b.inicio));

      // Dos franjas del mismo lugar y día no pueden solaparse.
      for (var i = 1; i < franjas.length; i++) {
        final anterior = franjas[i - 1];
        final actual = franjas[i];

        if (actual.inicio.isBefore(anterior.fin)) {
          throw FormatException(
            'Hay franjas horarias solapadas para el lugar ${dto.lugarId} '
            'el día ${_formatearFecha(fecha)}.',
          );
        }
      }

      _dias.add(
        DisponibilidadDia(
          lugarId: dto.lugarId,
          fecha: DateTime(fecha.year, fecha.month, fecha.day),
          franjas: List.unmodifiable(franjas),
        ),
      );
    }

    _validarCoberturaSemanal(espaciosRepository);
  }

  // Colección interna: solo el repositorio puede actualizar sus franjas.
  final List<DisponibilidadDia> _dias = [];

  /// Comprueba que cada lugar tenga siete días consecutivos de datos.
  void _validarCoberturaSemanal(EspaciosRepository espaciosRepository) {
    for (final espacio in espaciosRepository.obtenerTodos()) {
      for (final lugar in espacio.lugares) {
        final diasLugar = _dias.where((dia) => dia.lugarId == lugar.id).toList()
          ..sort((a, b) => a.fecha.compareTo(b.fecha));

        if (diasLugar.length != 7) {
          throw StateError(
            'El lugar ${lugar.id} debe tener siete días de disponibilidad; '
            'se han encontrado ${diasLugar.length}.',
          );
        }

        final hoy = DateTime.now();
        if (!_mismaFecha(diasLugar.first.fecha, hoy)) {
          throw StateError(
            'La disponibilidad del lugar ${lugar.id} debe comenzar hoy.',
          );
        }

        for (var i = 1; i < diasLugar.length; i++) {
          final diaEsperado = DateTime(
            diasLugar[i - 1].fecha.year,
            diasLugar[i - 1].fecha.month,
            diasLugar[i - 1].fecha.day + 1,
          );

          if (!_mismaFecha(diasLugar[i].fecha, diaEsperado)) {
            throw StateError(
              'La disponibilidad del lugar ${lugar.id} no cubre siete días '
              'consecutivos.',
            );
          }
        }
      }
    }
  }

  /// Devuelve hoy y los seis días siguientes para un lugar.
  List<DisponibilidadDia> obtenerSieteDias(String lugarId) {
    final hoy = DateTime.now();
    final inicio = DateTime(hoy.year, hoy.month, hoy.day);
    final fin = DateTime(inicio.year, inicio.month, inicio.day + 7);

    final resultado = _dias.where((dia) {
      return dia.lugarId == lugarId &&
          !dia.fecha.isBefore(inicio) &&
          dia.fecha.isBefore(fin);
    }).toList()..sort((a, b) => a.fecha.compareTo(b.fecha));

    return List.unmodifiable(resultado);
  }

  /// Busca la disponibilidad de un lugar en una fecha concreta.
  DisponibilidadDia? obtenerPorFecha(String lugarId, DateTime fecha) {
    for (final dia in _dias) {
      if (dia.lugarId == lugarId && _mismaFecha(dia.fecha, fecha)) {
        return dia;
      }
    }

    return null;
  }

  /// Comprueba que una franja concreta siga estando libre.
  bool estaDisponible(String lugarId, DateTime inicio, DateTime fin) {
    final dia = obtenerPorFecha(lugarId, inicio);
    if (dia == null || !_mismaFecha(inicio, fin)) return false;

    return dia.franjas.any((franja) {
      return franja.inicio.isAtSameMomentAs(inicio) &&
          franja.fin.isAtSameMomentAs(fin) &&
          franja.disponible;
    });
  }

  /// Comprueba que todas las franjas de una misma operación siguen libres.
  /// No modifica la disponibilidad.
  void validarFranjasDisponibles(
    String lugarId,
    List<FranjaDisponibilidad> franjas,
  ) {
    if (lugarId.trim().isEmpty || franjas.isEmpty) {
      throw ArgumentError('Hay que indicar un lugar y al menos una franja.');
    }

    final identificadoresFranjas = <String>{};

    for (final franja in franjas) {
      if (!franja.fin.isAfter(franja.inicio) ||
          !_mismaFecha(franja.inicio, franja.fin)) {
        throw const FormatException(
          'Una franja seleccionada tiene un intervalo no válido.',
        );
      }

      final identificador =
          '${franja.inicio.toIso8601String()}_${franja.fin.toIso8601String()}';
      if (!identificadoresFranjas.add(identificador)) {
        throw StateError('La misma franja se ha seleccionado más de una vez.');
      }

      if (!estaDisponible(lugarId, franja.inicio, franja.fin)) {
        throw StateError(
          'La franja del ${_formatearFecha(franja.inicio)} '
          'de ${_formatearHora(franja.inicio)} a ${_formatearHora(franja.fin)} '
          'ya no está disponible.',
        );
      }
    }
  }

  /// Marca varias franjas como ocupadas después de validarlas todas.
  /// Si alguna no está disponible, ninguna se modifica.
  void marcarOcupadas(String lugarId, List<FranjaDisponibilidad> franjas) {
    validarFranjasDisponibles(lugarId, franjas);

    for (final franja in franjas) {
      marcarOcupada(lugarId, franja.inicio, franja.fin);
    }
  }

  /// Marca como ocupada una franja existente que todavía esté libre.
  /// Si no existe o ya está ocupada, informa de la incoherencia.
  void marcarOcupada(String lugarId, DateTime inicio, DateTime fin) {
    final indiceDia = _dias.indexWhere(
      (dia) => dia.lugarId == lugarId && _mismaFecha(dia.fecha, inicio),
    );

    if (indiceDia == -1) {
      throw StateError(
        'No existe disponibilidad para el lugar $lugarId en la fecha indicada.',
      );
    }

    final dia = _dias[indiceDia];
    final indiceFranja = dia.franjas.indexWhere((franja) {
      return franja.inicio.isAtSameMomentAs(inicio) &&
          franja.fin.isAtSameMomentAs(fin);
    });

    if (indiceFranja == -1) {
      throw StateError(
        'La franja seleccionada no existe en la disponibilidad del lugar $lugarId.',
      );
    }

    if (!dia.franjas[indiceFranja].disponible) {
      throw StateError('La franja seleccionada ya está ocupada.');
    }

    final franjasActualizadas = List<FranjaDisponibilidad>.from(dia.franjas);
    final franja = franjasActualizadas[indiceFranja];

    franjasActualizadas[indiceFranja] = FranjaDisponibilidad(
      inicio: franja.inicio,
      fin: franja.fin,
      disponible: false,
    );

    _dias[indiceDia] = DisponibilidadDia(
      lugarId: dia.lugarId,
      fecha: dia.fecha,
      franjas: List.unmodifiable(franjasActualizadas),
    );
  }

  static bool _mismaFecha(DateTime primera, DateTime segunda) {
    return primera.year == segunda.year &&
        primera.month == segunda.month &&
        primera.day == segunda.day;
  }

  static String _crearClaveDia(String lugarId, DateTime fecha) {
    return '${lugarId}_${_formatearFecha(fecha)}';
  }

  static String _formatearFecha(DateTime fecha) {
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '${fecha.year}-$mes-$dia';
  }

  static String _formatearHora(DateTime fecha) {
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minutos = fecha.minute.toString().padLeft(2, '0');
    return '$hora:$minutos';
  }
}
