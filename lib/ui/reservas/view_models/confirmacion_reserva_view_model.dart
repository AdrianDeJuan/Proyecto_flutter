import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/reserva.dart';

/// Obtiene una reserva por su identificador para mostrar su confirmación.
class ConfirmacionReservaViewModel {
  ConfirmacionReservaViewModel({
    required String reservaId,
    required String usuarioId,
    required ReservasRepository repository,
  }) : reserva = _obtenerReservaPropia(
         repository: repository,
         reservaId: reservaId,
         usuarioId: usuarioId,
       );

  /// Devuelve la reserva solo si existe y pertenece a la sesión actual.
  /// Una reserva ajena y una inexistente producen el mismo estado vacío.
  static Reserva? _obtenerReservaPropia({
    required ReservasRepository repository,
    required String reservaId,
    required String usuarioId,
  }) {
    final reserva = repository.obtenerPorId(reservaId);

    if (reserva == null || reserva.usuario.id != usuarioId) {
      return null;
    }

    return reserva;
  }

  /// Será null si no existe o no pertenece al usuario de sesión.
  final Reserva? reserva;

  int get diasReservados => reserva?.diasReservados ?? 0;

  int get horasTotales => reserva?.horasTotales ?? 0;

  int get importeAlquilerCentimos => reserva?.importeAlquilerCentimos ?? 0;

  int get precioTotalCentimos => reserva?.precioTotalCentimos ?? 0;
}
