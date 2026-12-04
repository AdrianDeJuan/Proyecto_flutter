import 'package:flutter_proyecto_reservar_espacios/data/models/franja_disponibilidad_dto.dart';

class DisponibilidadDiaDto {
  const DisponibilidadDiaDto({
    required this.lugarId,
    required this.fechaIso,
    required this.franjas,
  });

  final String lugarId;
  final String fechaIso;
  final List<FranjaDisponibilidadDto> franjas;
}
