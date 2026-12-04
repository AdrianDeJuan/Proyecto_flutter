import 'package:flutter_proyecto_reservar_espacios/data/models/contacto_local_dto.dart';
import 'package:flutter_proyecto_reservar_espacios/data/models/lugar_dto.dart';

class EspacioDto {
  const EspacioDto({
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
  final ContactoLocalDto contacto;
  final bool destacado;
  final List<LugarDto> lugares;
}
