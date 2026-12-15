/// Intervalo de tiempo incluido dentro de una reserva.
/// Una reserva puede contener varias franjas en el mismo día o en días distintos.
class HorarioReserva {
  const HorarioReserva({
    required this.inicio,
    required this.fin,
  });

  final DateTime inicio;
  final DateTime fin;

  Duration get duracion => fin.difference(inicio);
}
