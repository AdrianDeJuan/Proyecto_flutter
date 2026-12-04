import 'package:flutter_proyecto_reservar_espacios/domain/models/franja_disponibilidad.dart';

class DisponibilidadDia {
  const DisponibilidadDia({
    required this.lugarId,
    required this.fecha,
    required this.franjas,
  });

  final String lugarId;
  final DateTime fecha;
  final List<FranjaDisponibilidad> franjas;
}
