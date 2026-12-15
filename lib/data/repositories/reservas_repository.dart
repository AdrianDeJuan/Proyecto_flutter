import '../models/reserva_dto.dart' as datos;
import '../services/datos_simulados_service.dart';

import '../../domain/models/horario_reserva.dart';
import '../../domain/models/reserva.dart' as dominio;
import '../../domain/models/servicio_contratado.dart';
import '../../utils/formato_utils.dart';

import 'espacios_repository.dart';
import 'usuarios_repository.dart';

/// Obtiene las reservas, resuelve sus relaciones y valida su coherencia.
///
/// Cada elemento de la colección representa una operación de reserva completa,
/// que puede contener varios horarios en fechas diferentes.
class ReservasRepository {
  ReservasRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
  }) : _espaciosRepository = espaciosRepository,
       _usuariosRepository = usuariosRepository {
    final reservasDto = service.leerReservas();

    for (final dto in reservasDto) {
      _comprobarIdentificadorDisponible(dto.id);
      final reserva = _validarYNormalizarReserva(_aDominio(dto));
      _validarSinSolapamiento(reserva);
      _reservas.add(reserva);
    }
  }

  final EspaciosRepository _espaciosRepository;
  final UsuariosRepository _usuariosRepository;

  // Cada elemento representa una reserva, aunque contenga varios días.
  final List<dominio.Reserva> _reservas = [];

  /// Devuelve las reservas de un usuario, ordenadas por su próximo/primer día.
  List<dominio.Reserva> obtenerPorUsuario(String usuarioId) {
    final resultado = _reservas
        .where((reserva) => reserva.usuario.id == usuarioId)
        .toList()
      ..sort(
        (a, b) => a.horarios.first.inicio.compareTo(b.horarios.first.inicio),
      );

    return List.unmodifiable(resultado);
  }

  /// Busca una reserva por su identificador.
  dominio.Reserva? obtenerPorId(String id) {
    for (final reserva in _reservas) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }

  /// Valida una reserva sin modificar la colección y devuelve su versión
  /// vinculada a los modelos de dominio del repositorio.
  dominio.Reserva validarReserva(dominio.Reserva reserva) {
    _comprobarIdentificadorDisponible(reserva.id);
    final reservaValidada = _validarYNormalizarReserva(reserva);
    _validarSinSolapamiento(reservaValidada);
    return reservaValidada;
  }

  /// Añade una única reserva, que puede contener varios días.
  dominio.Reserva agregarReserva(dominio.Reserva reserva) {
    final reservaValidada = validarReserva(reserva);
    _reservas.add(reservaValidada);
    return reservaValidada;
  }

  /// Confirma una reserva pendiente sin modificar sus demás datos.
  /// Devuelve false si no existe o ya no está pendiente.
  bool confirmarReserva(String reservaId) {
    final indice = _reservas.indexWhere(
      (reserva) => reserva.id == reservaId,
    );

    if (indice == -1) return false;

    final reservaActual = _reservas[indice];
    if (reservaActual.estado != dominio.EstadoReserva.pendiente) {
      return false;
    }

    _reservas[indice] = _copiarConEstado(
      reservaActual,
      dominio.EstadoReserva.confirmada,
    );

    return true;
  }

  /// Crea una copia inmutable de la reserva cambiando únicamente su estado.
  dominio.Reserva _copiarConEstado(
    dominio.Reserva reserva,
    dominio.EstadoReserva estado,
  ) {
    return dominio.Reserva(
      id: reserva.id,
      espacio: reserva.espacio,
      lugar: reserva.lugar,
      usuario: reserva.usuario,
      actividad: reserva.actividad,
      horarios: reserva.horarios,
      asistentes: reserva.asistentes,
      estado: estado,
      serviciosContratados: reserva.serviciosContratados,
      tarifaHoraCentimos: reserva.tarifaHoraCentimos,
      precioTotalCentimos: reserva.precioTotalCentimos,
      moneda: reserva.moneda,
    );
  }

  /// Comprueba que el identificador no esté vacío ni se haya utilizado.
  void _comprobarIdentificadorDisponible(String id) {
    if (id.trim().isEmpty) {
      throw StateError('El identificador de reserva no puede estar vacío.');
    }

    if (_reservas.any((reserva) => reserva.id == id)) {
      throw StateError('El identificador de reserva $id está duplicado.');
    }
  }

  /// Evita solapamientos entre cualquier horario de dos reservas activas.
  void _validarSinSolapamiento(
    dominio.Reserva reserva, {
    Iterable<dominio.Reserva>? existentes,
  }) {
    if (reserva.estado == dominio.EstadoReserva.cancelada) return;

    final reservasComparar = existentes ?? _reservas;

    for (final existente in reservasComparar) {
      if (existente.lugar.id != reserva.lugar.id ||
          existente.estado == dominio.EstadoReserva.cancelada) {
        continue;
      }

      for (final horarioNuevo in reserva.horarios) {
        for (final horarioExistente in existente.horarios) {
          final seSolapan = horarioNuevo.inicio.isBefore(
                horarioExistente.fin,
              ) &&
              horarioNuevo.fin.isAfter(horarioExistente.inicio);

          if (seSolapan) {
            throw FormatException(
              'Uno de los horarios de la reserva ${reserva.id} se solapa '
              'con la reserva ${existente.id} del lugar ${reserva.lugar.id}.',
            );
          }
        }
      }
    }
  }

  /// Convierte una ReservaDto a dominio y resuelve sus relaciones.
  dominio.Reserva _aDominio(datos.ReservaDto dto) {
    final lugar = _espaciosRepository.obtenerLugarPorId(dto.lugarId);
    final espacio = _espaciosRepository.obtenerEspacioPorLugarId(dto.lugarId);
    final usuario = _usuariosRepository.obtenerPorId(dto.usuarioId);

    if (lugar == null || espacio == null) {
      throw StateError(
        'No existe el lugar ${dto.lugarId} de la reserva ${dto.id}.',
      );
    }

    if (usuario == null) {
      throw StateError(
        'No existe el usuario ${dto.usuarioId} de la reserva ${dto.id}.',
      );
    }

    final horarios = dto.horarios.map((horarioDto) {
      final inicio = DateTime.tryParse(horarioDto.inicioIso);
      final fin = DateTime.tryParse(horarioDto.finIso);

      if (inicio == null || fin == null) {
        throw FormatException(
          'Un horario de la reserva ${dto.id} contiene fechas no válidas.',
        );
      }

      return HorarioReserva(inicio: inicio, fin: fin);
    }).toList();

    final extras = dto.serviciosContratados.map((extra) {
      return ServicioContratado(
        servicioId: extra.servicioId,
        nombre: extra.nombre,
        precioCentimos: extra.precioCentimos,
      );
    }).toList();

    return dominio.Reserva(
      id: dto.id,
      espacio: espacio,
      lugar: lugar,
      usuario: usuario,
      actividad: dto.actividad,
      horarios: List.unmodifiable(horarios),
      asistentes: dto.asistentes,
      estado: _convertirEstado(dto.codigoEstado),
      serviciosContratados: List.unmodifiable(extras),
      tarifaHoraCentimos: dto.tarifaHoraCentimos,
      precioTotalCentimos: dto.precioTotalCentimos,
      moneda: dto.moneda,
    );
  }

  /// Comprueba los datos de una reserva y devuelve una versión vinculada
  /// a los modelos de dominio originales del repositorio.
  dominio.Reserva _validarYNormalizarReserva(dominio.Reserva reserva) {
    final lugar = _espaciosRepository.obtenerLugarPorId(reserva.lugar.id);
    final espacio = _espaciosRepository.obtenerEspacioPorLugarId(
      reserva.lugar.id,
    );
    final usuario = _usuariosRepository.obtenerPorId(reserva.usuario.id);

    if (lugar == null || espacio == null) {
      throw StateError(
        'No existe el lugar ${reserva.lugar.id} de la reserva ${reserva.id}.',
      );
    }

    if (reserva.espacio.id != espacio.id) {
      throw FormatException(
        'El lugar ${lugar.id} no pertenece al espacio ${reserva.espacio.id} '
        'indicado en la reserva ${reserva.id}.',
      );
    }

    if (usuario == null) {
      throw StateError(
        'No existe el usuario ${reserva.usuario.id} de la reserva ${reserva.id}.',
      );
    }

    if (reserva.asistentes <= 0 || reserva.asistentes > lugar.aforo) {
      throw FormatException(
        'El número de asistentes de la reserva ${reserva.id} no es válido.',
      );
    }

    if (reserva.actividad.trim().isEmpty ||
        !lugar.admiteActividad(reserva.actividad)) {
      throw FormatException(
        'La actividad de la reserva ${reserva.id} no está admitida por el lugar.',
      );
    }

    if (reserva.tarifaHoraCentimos < 0 ||
        reserva.tarifaHoraCentimos != lugar.precioHoraCentimos) {
      throw FormatException(
        'La tarifa de la reserva ${reserva.id} no coincide con la del lugar.',
      );
    }

    if (reserva.moneda != lugar.moneda) {
      throw FormatException(
        'La moneda de la reserva ${reserva.id} no coincide con la del lugar.',
      );
    }

    if (reserva.horarios.isEmpty) {
      throw FormatException(
        'La reserva ${reserva.id} debe contener al menos un horario.',
      );
    }

    final horariosOrdenados = [...reserva.horarios]
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    final finPorFecha = <String, DateTime>{};
    final microsegundosPorHora = const Duration(hours: 1).inMicroseconds;

    for (final horario in horariosOrdenados) {
      final mismaFecha = _mismaFecha(horario.inicio, horario.fin);
      final duracion = horario.fin.difference(horario.inicio);
      final claveFecha = _claveFecha(horario.inicio);

      if (!horario.fin.isAfter(horario.inicio) ||
          !mismaFecha ||
          duracion.inMicroseconds % microsegundosPorHora != 0) {
        throw FormatException(
          'Cada horario de la reserva ${reserva.id} debe pertenecer a un '
          'único día y tener una duración positiva en horas completas.',
        );
      }

      // Se permiten varias franjas por día, pero nunca pueden solaparse.
      final finAnterior = finPorFecha[claveFecha];
      if (finAnterior != null && horario.inicio.isBefore(finAnterior)) {
        throw FormatException(
          'La reserva ${reserva.id} contiene horarios solapados el día '
          '${formatearFecha(horario.inicio)}.',
        );
      }

      if (finAnterior == null || horario.fin.isAfter(finAnterior)) {
        finPorFecha[claveFecha] = horario.fin;
      }
    }

    final identificadoresExtras = <String>{};
    final extrasValidados = <ServicioContratado>[];

    for (final extra in reserva.serviciosContratados) {
      if (extra.servicioId.trim().isEmpty ||
          !identificadoresExtras.add(extra.servicioId)) {
        throw FormatException(
          'Hay un servicio vacío o duplicado en la reserva ${reserva.id}.',
        );
      }

      final servicioDisponible = lugar.serviciosDisponibles.where(
        (servicio) => servicio.id == extra.servicioId,
      );

      if (servicioDisponible.isEmpty) {
        throw FormatException(
          'El servicio ${extra.servicioId} no pertenece al lugar ${lugar.id}.',
        );
      }

      if (extra.nombre.trim().isEmpty || extra.precioCentimos < 0) {
        throw FormatException(
          'El servicio ${extra.servicioId} de la reserva ${reserva.id} '
          'tiene un nombre vacío o un importe negativo.',
        );
      }

      // Conservamos el nombre y el precio aplicados en el momento de reservar.
      extrasValidados.add(
        ServicioContratado(
          servicioId: extra.servicioId,
          nombre: extra.nombre,
          precioCentimos: extra.precioCentimos,
        ),
      );
    }

    final totalExtras = extrasValidados.fold<int>(
      0,
      (total, extra) => total + extra.precioCentimos,
    );
    final horasTotales = horariosOrdenados.fold<int>(
      0,
      (total, horario) =>
          total + horario.duracion.inMicroseconds ~/ microsegundosPorHora,
    );
    // Cada extra se factura una sola vez por reserva, independientemente
    // del número de días o franjas que incluya.
    final totalEsperado = reserva.tarifaHoraCentimos * horasTotales +
        totalExtras;

    if (reserva.precioTotalCentimos < 0 ||
        reserva.precioTotalCentimos != totalEsperado) {
      throw FormatException(
        'El precio total de la reserva ${reserva.id} no coincide con su desglose.',
      );
    }

    // Devolvemos una única reserva con todos sus horarios ordenados.
    return dominio.Reserva(
      id: reserva.id,
      espacio: espacio,
      lugar: lugar,
      usuario: usuario,
      actividad: reserva.actividad,
      horarios: List.unmodifiable(horariosOrdenados),
      asistentes: reserva.asistentes,
      estado: reserva.estado,
      serviciosContratados: List.unmodifiable(extrasValidados),
      tarifaHoraCentimos: reserva.tarifaHoraCentimos,
      precioTotalCentimos: reserva.precioTotalCentimos,
      moneda: reserva.moneda,
    );
  }

  static bool _mismaFecha(DateTime primera, DateTime segunda) {
    return primera.year == segunda.year &&
        primera.month == segunda.month &&
        primera.day == segunda.day;
  }

  static String _claveFecha(DateTime fecha) {
    return '${fecha.year}-${fecha.month}-${fecha.day}';
  }

  /// Traduce el código del DTO al enum del dominio.
  static dominio.EstadoReserva _convertirEstado(String codigo) {
    switch (codigo) {
      case 'CONF':
        return dominio.EstadoReserva.confirmada;
      case 'PEND':
        return dominio.EstadoReserva.pendiente;
      case 'CANC':
        return dominio.EstadoReserva.cancelada;
      default:
        throw FormatException('Estado de reserva desconocido: $codigo');
    }
  }
}
