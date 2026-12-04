import 'package:flutter_proyecto_reservar_espacios/domain/models/servicio_extra.dart';

class Lugar {
  const Lugar({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.aforo,
    required this.serviciosDisponibles,
    required this.actividades,
    required this.equipamiento,
    required this.precioHoraCentimos,
    required this.moneda,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final int aforo;
  final List<ServicioExtra> serviciosDisponibles;
  final List<String> actividades;
  final List<String> equipamiento;
  final int precioHoraCentimos;
  final String moneda;

  bool admiteActividad(String actividad) {
    return actividades.contains(actividad);
  }
}
