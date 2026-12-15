import 'package:flutter_proyecto_reservar_espacios/data/models/horario_reserva_dto.dart';
import 'package:flutter_proyecto_reservar_espacios/data/models/servicio_contratado_dto.dart';

enum EstadoReserva { confirmada, pendiente, cancelada }

/// Datos de una reserva; puede contener varios intervalos en fechas distintas.
class ReservaDto {
  const ReservaDto({
    required this.id,
    required this.lugarId,
    required this.usuarioId,
    required this.actividad,
    required this.horarios,
    required this.asistentes,
    required this.codigoEstado,
    required this.serviciosContratados,
    required this.tarifaHoraCentimos,
    required this.precioTotalCentimos,
    required this.moneda,
  });

  // Identificadores que relacionan los datos.
  final String id;
  final String lugarId;
  final String usuarioId;

  final String actividad;
  final List<HorarioReservaDto> horarios;
  final int asistentes;
  final String codigoEstado;
  final List<ServicioContratadoDto> serviciosContratados;
  final int tarifaHoraCentimos;
  final int precioTotalCentimos;
  final String moneda;
}
