import 'package:flutter_proyecto_reservar_espacios/domain/models/espacio.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/servicio_contratado.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/usuario.dart';

enum EstadoReserva { confirmada, pendiente, cancelada }

class Reserva {
  const Reserva({
    required this.id,
    required this.espacio,
    required this.lugar,
    required this.usuario,
    required this.actividad,
    required this.inicio,
    required this.fin,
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
  final DateTime inicio;
  final DateTime fin;
  final int asistentes;
  final EstadoReserva estado;
  final List<ServicioContratado> serviciosContratados;

  // Conservamos estos importes como fotografía del precio
  // que tenía la reserva cuando se realizó.
  final int tarifaHoraCentimos;
  final int precioTotalCentimos;
  final String moneda;

  Duration get duracion => fin.difference(inicio);

  int get totalServiciosCentimos => serviciosContratados.fold<int>(
    0,
    (total, servicio) => total + servicio.precioCentimos,
  );
}
