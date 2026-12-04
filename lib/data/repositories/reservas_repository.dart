import '../models/reserva_dto.dart' as datos;
import '../services/datos_simulados_service.dart';

import '../../domain/models/reserva.dart' as dominio;
import '../../domain/models/servicio_contratado.dart';

import 'espacios_repository.dart';
import 'usuarios_repository.dart';

/// Consulta las reservas y resuelve sus referencias a lugares y usuarios.
class ReservasRepository {
  ReservasRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
  }) {
    final reservasDto = service.leerReservas();

    // Comprobamos que no se repitan los identificadores.
    final identificadores = <String>{};

    for (final dto in reservasDto) {
      if (dto.id.trim().isEmpty || !identificadores.add(dto.id)) {
        throw StateError('Hay un identificador de reserva vacío o duplicado.');
      }

      _reservas.add(_aDominio(dto, espaciosRepository, usuariosRepository));
    }
  }

  // La lista se mantiene dentro del repositorio para conservar
  // las reservas añadidas durante la ejecución de la aplicación.
  final List<dominio.Reserva> _reservas = [];

  /// Devuelve las reservas de un usuario concreto.
  List<dominio.Reserva> obtenerPorUsuario(String usuarioId) {
    final resultado =
        _reservas.where((reserva) => reserva.usuario.id == usuarioId).toList()
          ..sort((a, b) => b.inicio.compareTo(a.inicio));

    return List.unmodifiable(resultado);
  }

  /// Busca una reserva por su identificador.
  dominio.Reserva? obtenerPorId(String id) {
    for (final reserva in _reservas) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }

  /// Añade una reserva a la lista en memoria.
  void agregarReserva(dominio.Reserva reserva) {
    _reservas.add(reserva);
  }

  /// Convierte una ReservaDto y resuelve sus relaciones.
  static dominio.Reserva _aDominio(
    datos.ReservaDto dto,
    EspaciosRepository espaciosRepository,
    UsuariosRepository usuariosRepository,
  ) {
    // Buscamos el lugar reservado.
    final lugar = espaciosRepository.obtenerLugarPorId(dto.lugarId);

    // Buscamos el espacio al que pertenece ese lugar.
    final espacio = espaciosRepository.obtenerEspacioPorLugarId(dto.lugarId);

    final usuario = usuariosRepository.obtenerPorId(dto.usuarioId);

    // Comprobamos que todas las relaciones existan.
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

    // Comprobamos los asistentes según el aforo del lugar.
    if (dto.asistentes <= 0 || dto.asistentes > lugar.aforo) {
      throw FormatException(
        'El número de asistentes de la reserva ${dto.id} no es válido.',
      );
    }

    // Comprobamos que la actividad esté permitida en ese lugar.
    if (!lugar.admiteActividad(dto.actividad)) {
      throw FormatException(
        'La actividad de la reserva ${dto.id} no está admitida por el lugar.',
      );
    }

    // Comprobamos que la tarifa y la moneda correspondan al lugar.
    if (dto.tarifaHoraCentimos < 0 ||
        dto.tarifaHoraCentimos != lugar.precioHoraCentimos) {
      throw FormatException(
        'La tarifa de la reserva ${dto.id} no coincide con la del lugar.',
      );
    }

    if (dto.moneda != lugar.moneda) {
      throw FormatException(
        'La moneda de la reserva ${dto.id} no coincide con la del lugar.',
      );
    }

    // Comprobamos las fechas y la duración.
    final inicio = DateTime.parse(dto.inicioIso);
    final fin = DateTime.parse(dto.finIso);

    final minutos = fin.difference(inicio).inMinutes;

    if (minutos <= 0 || minutos % 60 != 0) {
      throw StateError('El intervalo de la reserva ${dto.id} no es válido.');
    }

    // Comprobamos que los extras pertenezcan al lugar
    // y que no estén repetidos ni tengan precios negativos.
    final identificadoresExtras = <String>{};

    final extras = dto.serviciosContratados.map((extra) {
      if (extra.servicioId.trim().isEmpty ||
          !identificadoresExtras.add(extra.servicioId)) {
        throw FormatException(
          'Hay un servicio vacío o duplicado en la reserva ${dto.id}.',
        );
      }

      if (extra.precioCentimos < 0) {
        throw FormatException(
          'Un servicio de la reserva ${dto.id} tiene un precio negativo.',
        );
      }

      final perteneceAlLugar = lugar.serviciosDisponibles.any(
        (servicio) => servicio.id == extra.servicioId,
      );

      if (!perteneceAlLugar) {
        throw FormatException(
          'El servicio ${extra.servicioId} no pertenece al lugar ${lugar.id}.',
        );
      }

      return ServicioContratado(
        servicioId: extra.servicioId,
        nombre: extra.nombre,
        precioCentimos: extra.precioCentimos,
      );
    }).toList();

    // Calculamos el total de los extras.
    final totalExtras = extras.fold<int>(
      0,
      (total, extra) => total + extra.precioCentimos,
    );

    // Calculamos el precio esperado de la reserva.
    final totalEsperado =
        dto.tarifaHoraCentimos * (minutos ~/ 60) + totalExtras;

    if (dto.precioTotalCentimos != totalEsperado) {
      throw StateError(
        'El precio de la reserva ${dto.id} no coincide con su desglose.',
      );
    }

    return dominio.Reserva(
      id: dto.id,
      espacio: espacio,
      lugar: lugar,
      usuario: usuario,
      actividad: dto.actividad,
      inicio: inicio,
      fin: fin,
      asistentes: dto.asistentes,
      estado: _convertirEstado(dto.codigoEstado),
      serviciosContratados: List.unmodifiable(extras),
      tarifaHoraCentimos: dto.tarifaHoraCentimos,
      precioTotalCentimos: dto.precioTotalCentimos,
      moneda: dto.moneda,
    );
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
