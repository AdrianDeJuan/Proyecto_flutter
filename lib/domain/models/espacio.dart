import 'package:flutter_proyecto_reservar_espacios/domain/models/contacto_local.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';

class Espacio {
  const Espacio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.ubicacion,
    required this.horario,
    required this.condicionesUso,
    required this.imagenAsset,
    required this.imagenesAssets,
    required this.sitioWeb,
    required this.contacto,
    required this.destacado,
    required this.lugares,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String ubicacion;
  final String horario;
  final String condicionesUso;
  final String imagenAsset;
  final List<String> imagenesAssets;
  final String? sitioWeb;
  final ContactoLocal contacto;
  final bool destacado;
  final List<Lugar> lugares;

  // Conservamos este método para no romper las partes
  // de la aplicación que ya lo utilizan.
  bool admiteActividad(String actividad) {
    return lugares.any((lugar) => lugar.admiteActividad(actividad));
  }
}
