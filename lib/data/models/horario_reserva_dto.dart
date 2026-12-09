/// DTO de un intervalo horario incluido en una reserva.
class HorarioReservaDto {
  const HorarioReservaDto({
    required this.inicioIso,
    required this.finIso,
  });

  final String inicioIso;
  final String finIso;
}
