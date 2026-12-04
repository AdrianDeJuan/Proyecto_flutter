import 'package:flutter/foundation.dart';

import '../../../data/repositories/disponibilidad_repository.dart';
import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';
import '../../../data/repositories/usuarios_repository.dart';

import '../../../domain/models/disponibilidad_dia.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/servicio_extra.dart';
import '../../../domain/models/servicio_contratado.dart';
import '../../../domain/models/usuario.dart';

import '../../../utils/formato_utils.dart';

/// Gestiona las selecciones y los cálculos del formulario de reserva.
class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    required String lugarId,
    required EspaciosRepository espaciosRepository,
    required UsuariosRepository usuariosRepository,
    required ReservasRepository reservasRepository,
    required DisponibilidadRepository disponibilidadRepository,
  }) : lugar = espaciosRepository.obtenerLugarPorId(lugarId),
       espacio = espaciosRepository.obtenerEspacioPorLugarId(lugarId),
       _usuario = usuariosRepository.obtenerUsuarioDemo(),
       _reservasRepository = reservasRepository,
       _disponibilidadRepository = disponibilidadRepository {
    // Si el lugar no existe, no hay formulario que preparar.
    final lugarActual = lugar;
    if (lugarActual == null) return;

    // Seleccionamos la primera actividad admitida, si existe.
    if (lugarActual.actividades.isNotEmpty) {
      _actividad = lugarActual.actividades.first;
    }

    // Seleccionamos el primer día que tenga alguna franja libre.
    for (final dia in _diasDisponibles) {
      final franjasLibres = dia.franjas.where((franja) => franja.disponible);

      if (franjasLibres.isNotEmpty) {
        _fecha = normalizarFecha(dia.fecha);
        _franja = franjasLibres.first;
        break;
      }
    }
  }

  // Lugar concreto que se va a reservar.
  final Lugar? lugar;

  // Espacio general al que pertenece ese lugar.
  final Espacio? espacio;

  final Usuario _usuario;
  final ReservasRepository _reservasRepository;
  final DisponibilidadRepository _disponibilidadRepository;

  String? _actividad;
  DateTime? _fecha;
  FranjaDisponibilidad? _franja;
  int _asistentes = 1;

  final Set<String> _serviciosSeleccionados = {};

  String? get actividad => _actividad;
  DateTime? get fecha => _fecha;
  FranjaDisponibilidad? get franja => _franja;
  int get asistentes => _asistentes;

  /// Devuelve los servicios elegidos sin exponer el Set interno.
  List<ServicioExtra> get serviciosSeleccionados {
    final lugarActual = lugar;
    if (lugarActual == null) return const [];

    return List.unmodifiable(
      lugarActual.serviciosDisponibles.where(
        (servicio) => _serviciosSeleccionados.contains(servicio.id),
      ),
    );
  }

  // Consultamos los siete días del lugar seleccionado.
  List<DisponibilidadDia> get _diasDisponibles {
    final lugarActual = lugar;
    if (lugarActual == null) return const [];

    return _disponibilidadRepository.obtenerSieteDias(lugarActual.id);
  }

  List<DisponibilidadDia> get diasDisponibles => _diasDisponibles;

  /// Franjas del día seleccionado.
  List<FranjaDisponibilidad> get franjasDelDia {
    final lugarActual = lugar;
    final fechaActual = _fecha;

    if (lugarActual == null || fechaActual == null) {
      return const [];
    }

    final dia = _disponibilidadRepository.obtenerPorFecha(
      lugarActual.id,
      fechaActual,
    );

    return dia?.franjas ?? const [];
  }

  /// Calcula las horas de la franja seleccionada.
  int get horasReserva {
    final intervalo = _franja;
    if (intervalo == null) return 0;

    return intervalo.fin.difference(intervalo.inicio).inMinutes ~/ 60;
  }

  /// Precio de las horas reservadas, sin extras.
  int get precioBaseCentimos => (lugar?.precioHoraCentimos ?? 0) * horasReserva;

  /// Suma el precio de los servicios elegidos.
  int get precioServiciosCentimos => serviciosSeleccionados.fold<int>(
    0,
    (total, servicio) => total + servicio.precioCentimos,
  );

  /// Total de la reserva en céntimos.
  int get precioTotalCentimos => precioBaseCentimos + precioServiciosCentimos;

  /// Comprueba si todos los datos de la reserva son válidos.
  bool get puedeConfirmar {
    final lugarActual = lugar;
    final intervalo = _franja;
    final actividadActual = _actividad;

    return espacio != null &&
        lugarActual != null &&
        actividadActual != null &&
        lugarActual.admiteActividad(actividadActual) &&
        _fecha != null &&
        intervalo != null &&
        intervalo.disponible &&
        _asistentes > 0 &&
        _asistentes <= lugarActual.aforo;
  }

  void cambiarActividad(String? actividad) {
    if (actividad != null && (lugar?.admiteActividad(actividad) ?? false)) {
      _actividad = actividad;
      notifyListeners();
    }
  }

  void cambiarFecha(DateTime fecha) {
    _fecha = normalizarFecha(fecha);
    _franja = null;

    // Al cambiar la fecha, elegimos la primera franja libre.
    for (final franja in franjasDelDia) {
      if (franja.disponible) {
        _franja = franja;
        break;
      }
    }

    notifyListeners();
  }

  void cambiarFranja(FranjaDisponibilidad? franja) {
    _franja = franja;
    notifyListeners();
  }

  void cambiarAsistentes(int asistentes) {
    final aforoMaximo = lugar?.aforo ?? 1;

    if (asistentes < 1) {
      _asistentes = 1;
    } else if (asistentes > aforoMaximo) {
      _asistentes = aforoMaximo;
    } else {
      _asistentes = asistentes;
    }

    notifyListeners();
  }

  void alternarServicio(String servicioId, bool seleccionado) {
    final lugarActual = lugar;

    // Solo permitimos seleccionar servicios de este lugar.
    final servicioExiste =
        lugarActual?.serviciosDisponibles.any(
          (servicio) => servicio.id == servicioId,
        ) ??
        false;

    if (!servicioExiste) return;

    if (seleccionado) {
      _serviciosSeleccionados.add(servicioId);
    } else {
      _serviciosSeleccionados.remove(servicioId);
    }

    notifyListeners();
  }

  /// Crea y conserva la reserva en memoria para mostrar la confirmación.
  Reserva confirmar() {
    final espacioActual = espacio;
    final lugarActual = lugar;

    if (!puedeConfirmar || espacioActual == null || lugarActual == null) {
      throw StateError(
        'La reserva todavía no tiene todos los datos necesarios.',
      );
    }

    final intervalo = _franja!;

    final extras = serviciosSeleccionados.map((servicio) {
      return ServicioContratado(
        servicioId: servicio.id,
        nombre: servicio.nombre,
        precioCentimos: servicio.precioCentimos,
      );
    }).toList();

    final reserva = Reserva(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      espacio: espacioActual,
      lugar: lugarActual,
      usuario: _usuario,
      actividad: _actividad!,
      inicio: intervalo.inicio,
      fin: intervalo.fin,
      asistentes: _asistentes,
      estado: EstadoReserva.pendiente,
      serviciosContratados: List.unmodifiable(extras),
      tarifaHoraCentimos: lugarActual.precioHoraCentimos,
      precioTotalCentimos: precioTotalCentimos,
      moneda: lugarActual.moneda,
    );

    // El repositorio conserva la reserva durante esta ejecución.
    _reservasRepository.agregarReserva(reserva);

    // Solo ocupamos la franja del lugar seleccionado.
    _disponibilidadRepository.marcarOcupada(
      lugarActual.id,
      intervalo.inicio,
      intervalo.fin,
    );

    return reserva;
  }
}
