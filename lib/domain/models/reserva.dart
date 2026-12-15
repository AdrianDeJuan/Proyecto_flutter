import 'package:flutter_proyecto_reservar_espacios/domain/models/espacio.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/horario_reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/servicio_contratado.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/usuario.dart';

enum EstadoReserva { confirmada, pendiente, cancelada }

/// Una operación de reserva que puede incluir varios días y horarios.
class Reserva {
  const Reserva({
    required this.id,
    required this.espacio,
    required this.lugar,
    required this.usuario,
    required this.actividad,
    required this.horarios,
    required this.asistentes,
    required this.estado,
    required this.serviciosContratados,
    required this.tarifaHoraCentimos,
    required this.precioTotalCentimos,
    required this.moneda,
  });

  final String id;

  // Recinto al que pertenece el lugar.
  final Espacio espacio;

  // Zona concreta que se está reservando.
  final Lugar lugar;

  final Usuario usuario;
  final String actividad;

  // Intervalos reservados. Una misma fecha puede contener varias franjas.
  final List<HorarioReserva> horarios;

  final int asistentes;
  final EstadoReserva estado;

  // Servicios adicionales seleccionados para la reserva completa.
  final List<ServicioContratado> serviciosContratados;

  // Conservamos los importes como fotografía del precio al reservar.
  final int tarifaHoraCentimos;
  final int precioTotalCentimos;
  final String moneda;

  int get diasReservados => horarios
      .map((horario) => DateTime(
            horario.inicio.year,
            horario.inicio.month,
            horario.inicio.day,
          ))
      .toSet()
      .length;

  int get horasTotales => horarios.fold<int>(
        0,
        (total, horario) => total + horario.duracion.inMinutes ~/ 60,
      );

  Duration get duracionTotal => horarios.fold<Duration>(
        Duration.zero,
        (total, horario) => total + horario.duracion,
      );

  int get importeAlquilerCentimos => tarifaHoraCentimos * horasTotales;

  /// Importe total de los extras: cada servicio se cobra una sola vez.
  int get totalServiciosCentimos => serviciosContratados.fold<int>(
        0,
        (total, servicio) => total + servicio.precioCentimos,
      );
}
