import 'package:flutter/foundation.dart';

import '../../../data/repositories/reservas_repository.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/usuario.dart';
import '../../core/view_models/sesion_view_model.dart';

/// Gestiona las reservas del usuario que tiene la sesión iniciada.
class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({
    required ReservasRepository repository,
    required SesionViewModel sesionViewModel,
  }) : _repository = repository,
       _sesionViewModel = sesionViewModel {
    // Escuchamos los cambios de la sesión.
    _sesionViewModel.addListener(_notificarCambioSesion);
  }

  final ReservasRepository _repository;
  final SesionViewModel _sesionViewModel;

  /// Usuario que tiene la sesión iniciada.
  Usuario? get usuarioActual => _sesionViewModel.usuarioActual;

  /// Indica si hay una sesión activa.
  bool get haySesion => _sesionViewModel.haySesion;

  /// Devuelve las reservas del usuario actual.
  List<Reserva> get reservas {
    final usuario = usuarioActual;

    if (usuario == null) {
      return const [];
    }

    return _repository.obtenerPorUsuario(usuario.id);
  }

  /// Notifica que el repositorio de reservas ha cambiado.
  void notificarCambios() {
    notifyListeners();
  }

  /// Confirma una reserva del usuario actual.
  bool confirmarReserva(String reservaId) {
    final usuario = usuarioActual;

    if (usuario == null) return false;

    // Comprobamos que la reserva pertenece al usuario de la sesión.
    final reserva = _repository.obtenerPorId(reservaId);

    if (reserva == null || reserva.usuario.id != usuario.id) {
      return false;
    }

    final confirmada = _repository.confirmarReserva(reservaId);

    if (confirmada) {
      notifyListeners();
    }

    return confirmada;
  }

  /// Notifica los cambios producidos en la sesión.
  void _notificarCambioSesion() {
    notifyListeners();
  }

  @override
  void dispose() {
    _sesionViewModel.removeListener(_notificarCambioSesion);
    super.dispose();
  }
}
