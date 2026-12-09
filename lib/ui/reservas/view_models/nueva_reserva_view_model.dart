import 'package:flutter/foundation.dart';

import '../../../data/repositories/disponibilidad_repository.dart';
import '../../../data/repositories/espacios_repository.dart';
import '../../../data/repositories/reservas_repository.dart';

import '../../../domain/models/disponibilidad_dia.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../domain/models/horario_reserva.dart';
import '../../../domain/models/reserva.dart';
import '../../../domain/models/servicio_extra.dart';
import '../../../domain/models/servicio_contratado.dart';
import '../../core/view_models/sesion_view_model.dart';

import '../../../utils/formato_utils.dart';

/// Gestiona las selecciones y los cálculos del formulario de reserva.
/// Cada fecha puede contener una o varias franjas horarias.
class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    required String lugarId,
    required EspaciosRepository espaciosRepository,
    required SesionViewModel sesionViewModel,
    required ReservasRepository reservasRepository,
    required DisponibilidadRepository disponibilidadRepository,
  }) : lugar = espaciosRepository.obtenerLugarPorId(lugarId),
       espacio = espaciosRepository.obtenerEspacioPorLugarId(lugarId),
       _sesionViewModel = sesionViewModel,
       _reservasRepository = reservasRepository,
       _disponibilidadRepository = disponibilidadRepository,
       usuarioIdBorrador = sesionViewModel.usuarioActual?.id {
    _sesionViewModel.addListener(_notificarCambioSesion);

    final lugarActual = lugar;
    if (lugarActual == null) return;

    if (lugarActual.actividades.isNotEmpty) {
      _actividad = lugarActual.actividades.first;
    }

    // Seleccionamos inicialmente el primer día que tenga una franja futura.
    for (final dia in _diasDisponibles) {
      final franjasLibres = franjasDisponiblesPara(dia.fecha);

      if (franjasLibres.isNotEmpty) {
        _franjasSeleccionadas[normalizarFecha(dia.fecha)] = [
          franjasLibres.first,
        ];
        break;
      }
    }

    _firmaInicial = _crearFirmaActual();
  }

  final Lugar? lugar;
  final Espacio? espacio;

  final SesionViewModel _sesionViewModel;
  final ReservasRepository _reservasRepository;
  final DisponibilidadRepository _disponibilidadRepository;

  /// Usuario al que pertenece este borrador.
  final String? usuarioIdBorrador;

  String _firmaInicial = '';
  Reserva? _reservaCreada;

  String? _actividad;
  int _asistentes = 1;

  // La clave es la fecha normalizada y el valor son sus franjas seleccionadas.
  final Map<DateTime, List<FranjaDisponibilidad>> _franjasSeleccionadas = {};
  final Set<String> _serviciosSeleccionados = {};

  String? get actividad => _actividad;
  int get asistentes => _asistentes;
  String? get lugarId => lugar?.id;
  String? get espacioId => espacio?.id;
  bool get reservaCreada => _reservaCreada != null;

  /// Un formulario está modificado cuando sus valores difieren de los
  /// valores iniciales (o de los últimos valores restablecidos).
  bool get tieneCambios => _crearFirmaActual() != _firmaInicial;

  /// Devuelve las fechas seleccionadas, ordenadas cronológicamente.
  List<DateTime> get fechasSeleccionadas {
    final fechas =
        _franjasSeleccionadas.entries
            .where((entrada) => entrada.value.isNotEmpty)
            .map((entrada) => entrada.key)
            .toList()
          ..sort((a, b) => a.compareTo(b));
    return List.unmodifiable(fechas);
  }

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

  List<DisponibilidadDia> get _diasDisponibles {
    final lugarActual = lugar;
    if (lugarActual == null) return const [];

    return _disponibilidadRepository.obtenerSieteDias(lugarActual.id);
  }

  List<DisponibilidadDia> get diasDisponibles => _diasDisponibles;

  /// Indica si una fecha está seleccionada.
  bool fechaSeleccionada(DateTime fecha) {
    return _franjasSeleccionadas[normalizarFecha(fecha)]?.isNotEmpty ?? false;
  }

  /// Devuelve las franjas que siguen libres y cuya hora aún no ha pasado.
  List<FranjaDisponibilidad> franjasDisponiblesPara(DateTime fecha) {
    final lugarActual = lugar;
    if (lugarActual == null) return const [];

    final dia = _disponibilidadRepository.obtenerPorFecha(
      lugarActual.id,
      fecha,
    );
    if (dia == null) return const [];

    final ahora = DateTime.now();
    return List.unmodifiable(
      dia.franjas.where(
        (franja) => franja.disponible && franja.inicio.isAfter(ahora),
      ),
    );
  }

  /// Devuelve todas las franjas seleccionadas para una fecha concreta.
  List<FranjaDisponibilidad> franjasSeleccionadasPara(DateTime fecha) {
    final franjas = _franjasSeleccionadas[normalizarFecha(fecha)] ?? const [];
    return List.unmodifiable(franjas);
  }

  /// Indica si una franja concreta está seleccionada para una fecha.
  bool estaFranjaSeleccionada(DateTime fecha, FranjaDisponibilidad franja) {
    return franjasSeleccionadasPara(fecha).any((seleccionada) {
      return seleccionada.inicio.isAtSameMomentAs(franja.inicio) &&
          seleccionada.fin.isAtSameMomentAs(franja.fin);
    });
  }

  /// Selecciona o deselecciona un día.
  /// Al seleccionarlo, propone la primera franja que siga libre.
  void alternarFecha(DateTime fecha, bool seleccionada) {
    final fechaNormalizada = normalizarFecha(fecha);

    if (seleccionada) {
      if (_franjasSeleccionadas.containsKey(fechaNormalizada)) return;

      final franjasLibres = franjasDisponiblesPara(fechaNormalizada);
      if (franjasLibres.isEmpty) return;

      _franjasSeleccionadas[fechaNormalizada] = [franjasLibres.first];
    } else {
      _franjasSeleccionadas.remove(fechaNormalizada);
    }

    notifyListeners();
  }

  /// Añade o quita una franja de una fecha sin afectar a las demás.
  void alternarFranja(
    DateTime fecha,
    FranjaDisponibilidad franja,
    bool seleccionada,
  ) {
    final fechaNormalizada = normalizarFecha(fecha);
    final actuales = _franjasSeleccionadas[fechaNormalizada];

    if (actuales == null) return;

    if (seleccionada) {
      // Solo permitimos añadir una franja que siga libre.
      final sigueDisponible = franjasDisponiblesPara(fechaNormalizada).any(
        (disponible) =>
            disponible.inicio.isAtSameMomentAs(franja.inicio) &&
            disponible.fin.isAtSameMomentAs(franja.fin),
      );
      if (!sigueDisponible) return;

      final yaSeleccionada = actuales.any(
        (actual) =>
            actual.inicio.isAtSameMomentAs(franja.inicio) &&
            actual.fin.isAtSameMomentAs(franja.fin),
      );
      if (yaSeleccionada) return;

      // Evitamos solapamientos entre las franjas elegidas para el mismo día.
      final seSolapa = actuales.any(
        (actual) =>
            franja.inicio.isBefore(actual.fin) &&
            franja.fin.isAfter(actual.inicio),
      );
      if (seSolapa) return;

      actuales.add(franja);
      actuales.sort((a, b) => a.inicio.compareTo(b.inicio));
    } else {
      actuales.removeWhere(
        (actual) =>
            actual.inicio.isAtSameMomentAs(franja.inicio) &&
            actual.fin.isAtSameMomentAs(franja.fin),
      );

      // Si no queda ninguna franja, el día deja de estar seleccionado.
      if (actuales.isEmpty) {
        _franjasSeleccionadas.remove(fechaNormalizada);
      }
    }

    notifyListeners();
  }

  /// Devuelve todas las franjas seleccionadas, ordenadas por fecha y hora.
  List<FranjaDisponibilidad> get todasLasFranjasSeleccionadas {
    final franjas =
        fechasSeleccionadas
            .expand((fecha) => _franjasSeleccionadas[fecha] ?? const [])
            .toList()
          ..sort((a, b) => a.inicio.compareTo(b.inicio));
    return List.unmodifiable(franjas);
  }

  /// Número de horas seleccionadas para una fecha concreta.
  int horasSeleccionadasPara(DateTime fecha) {
    return franjasSeleccionadasPara(fecha).fold<int>(
      0,
      (total, franja) =>
          total + franja.fin.difference(franja.inicio).inMinutes ~/ 60,
    );
  }

  /// Número total de horas reservadas sumando todas las franjas.
  int get horasTotales => todasLasFranjasSeleccionadas.fold<int>(
    0,
    (total, franja) =>
        total + franja.fin.difference(franja.inicio).inMinutes ~/ 60,
  );

  /// Importe del alquiler de todas las franjas seleccionadas.
  int get precioBaseCentimos {
    final tarifa = lugar?.precioHoraCentimos ?? 0;
    return todasLasFranjasSeleccionadas.fold<int>(
      0,
      (total, franja) =>
          total +
          tarifa * (franja.fin.difference(franja.inicio).inMinutes ~/ 60),
    );
  }

  /// Cada extra se cobra una sola vez por reserva, aunque incluya varios días.
  int get precioServiciosCentimos => serviciosSeleccionados.fold<int>(
    0,
    (total, servicio) => total + servicio.precioCentimos,
  );

  /// Importe conjunto de todas las fechas seleccionadas.
  int get precioTotalCentimos => precioBaseCentimos + precioServiciosCentimos;

  /// Valida que la actividad pertenezca a las opciones del lugar.
  String? validarActividad(String? valor) {
    final lugarActual = lugar;
    if (valor == null || valor.trim().isEmpty) {
      return 'Selecciona una actividad.';
    }
    if (lugarActual == null || !lugarActual.admiteActividad(valor)) {
      return 'La actividad no está disponible para este lugar.';
    }
    return null;
  }

  /// Valida la estructura de las fechas y franjas sin consultar el repositorio.
  /// Este método se usa desde los validadores del Form, incluso mientras se
  /// escribe; por eso solo debe realizar comprobaciones locales.
  String? validarHorarios() {
    final franjas = todasLasFranjasSeleccionadas;
    if (lugar == null || franjas.isEmpty) {
      return 'Selecciona al menos una fecha y un horario.';
    }

    final ahora = DateTime.now();
    for (final franja in franjas) {
      final duracion = franja.fin.difference(franja.inicio);
      final mismaFecha = franja.inicio.year == franja.fin.year &&
          franja.inicio.month == franja.fin.month &&
          franja.inicio.day == franja.fin.day;
      final horasEnPunto = franja.inicio.minute == 0 &&
          franja.inicio.second == 0 &&
          franja.inicio.millisecond == 0 &&
          franja.inicio.microsecond == 0 &&
          franja.fin.minute == 0 &&
          franja.fin.second == 0 &&
          franja.fin.millisecond == 0 &&
          franja.fin.microsecond == 0;

      if (!mismaFecha ||
          !horasEnPunto ||
          !franja.inicio.isAfter(ahora) ||
          !franja.fin.isAfter(franja.inicio) ||
          duracion.inMinutes < 60 ||
          duracion.inMinutes % 60 != 0) {
        return 'Revisa las fechas y los horarios. Deben ser futuros, en punto y durar al menos una hora.';
      }
    }

    return null;
  }

  /// Consulta al repositorio si las franjas siguen libres.
  /// Se ejecuta al pasar a revisión y de nuevo al confirmar definitivamente.
  String? validarDisponibilidad() {
    final lugarActual = lugar;
    final franjas = todasLasFranjasSeleccionadas;
    if (lugarActual == null) {
      return 'No se ha encontrado el lugar seleccionado.';
    }
    if (franjas.isEmpty) {
      return 'Selecciona al menos una fecha y un horario.';
    }

    for (final franja in franjas) {
      if (!_disponibilidadRepository.estaDisponible(
        lugarActual.id,
        franja.inicio,
        franja.fin,
      )) {
        return 'Una de las franjas seleccionadas ya no está disponible. Revisa los horarios.';
      }
    }

    return null;
  }

  /// Valida el número entero de asistentes dentro del aforo.
  String? validarAsistentes(int? valor) {
    final aforo = lugar?.aforo ?? 0;
    if (valor == null || valor < 1 || valor > aforo) {
      return 'El número de asistentes debe estar entre 1 y $aforo.';
    }
    return null;
  }

  /// Comprueba que todos los extras elegidos pertenecen al lugar.
  String? validarExtras() {
    final idsDisponibles = lugar?.serviciosDisponibles
            .map((servicio) => servicio.id)
            .toSet() ??
        <String>{};
    if (!_serviciosSeleccionados.every(idsDisponibles.contains)) {
      return 'Hay un servicio que no está disponible para este lugar.';
    }
    return null;
  }

  /// Comprueba que los campos locales y la sesión sean correctos.
  /// La disponibilidad se consulta por separado, no en cada reconstrucción.
  bool get sesionValida =>
      usuarioIdBorrador != null &&
      _sesionViewModel.usuarioActual?.id == usuarioIdBorrador;

  bool validarFormulario() {
    return validarActividad(_actividad) == null &&
        validarHorarios() == null &&
        validarAsistentes(_asistentes) == null &&
        validarExtras() == null &&
        sesionValida;
  }

  /// Firma estable de los valores para detectar cambios reales.
  String _crearFirmaActual() {
    final valores = <String>[
      'actividad:${_actividad ?? ''}',
      'asistentes:$_asistentes',
    ];

    for (final franja in todasLasFranjasSeleccionadas) {
      valores.add(
        'franja:${franja.inicio.toIso8601String()}/${franja.fin.toIso8601String()}',
      );
    }

    final servicios = _serviciosSeleccionados.toList()..sort();
    valores.addAll(servicios.map((id) => 'servicio:$id'));
    return valores.join('|');
  }

  /// Restablece el formulario a sus valores iniciales.
  void limpiar() {
    _actividad = lugar?.actividades.isNotEmpty == true
        ? lugar!.actividades.first
        : null;
    _asistentes = 1;
    _franjasSeleccionadas.clear();
    _serviciosSeleccionados.clear();

    for (final dia in _diasDisponibles) {
      final franjasLibres = franjasDisponiblesPara(dia.fecha);
      if (franjasLibres.isNotEmpty) {
        _franjasSeleccionadas[normalizarFecha(dia.fecha)] = [
          franjasLibres.first,
        ];
        break;
      }
    }

    _firmaInicial = _crearFirmaActual();
    notifyListeners();
  }

  /// Indica si el borrador sigue completo y disponible para confirmarse.
  bool get puedeConfirmar => !reservaCreada && validarFormulario();

  void cambiarActividad(String? actividad) {
    if (actividad != null && (lugar?.admiteActividad(actividad) ?? false)) {
      _actividad = actividad;
      notifyListeners();
    }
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

  /// Crea una única reserva con todos los días y ocupa sus franjas.
  /// Valida la reserva y comprueba la disponibilidad antes de guardarla.
  Reserva confirmar() {
    final reservaExistente = _reservaCreada;
    if (reservaExistente != null) return reservaExistente;

    final lugarActual = lugar;
    final espacioActual = espacio;
    final usuarioActual = _sesionViewModel.usuarioActual;

    if (!puedeConfirmar ||
        lugarActual == null ||
        espacioActual == null ||
        usuarioActual == null) {
      throw StateError(
        'La reserva todavía no tiene todos los datos necesarios.',
      );
    }

    final extrasContratados = serviciosSeleccionados.map((servicio) {
      return ServicioContratado(
        servicioId: servicio.id,
        nombre: servicio.nombre,
        precioCentimos: servicio.precioCentimos,
      );
    }).toList();

    final franjas = todasLasFranjasSeleccionadas;

    final horarios = franjas
        .map((franja) => HorarioReserva(inicio: franja.inicio, fin: franja.fin))
        .toList();

    final reserva = Reserva(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      espacio: espacioActual,
      lugar: lugarActual,
      usuario: usuarioActual,
      actividad: _actividad!,
      horarios: List.unmodifiable(horarios),
      asistentes: _asistentes,
      estado: EstadoReserva.confirmada,
      serviciosContratados: List.unmodifiable(extrasContratados),
      tarifaHoraCentimos: lugarActual.precioHoraCentimos,
      precioTotalCentimos: precioTotalCentimos,
      moneda: lugarActual.moneda,
    );

    // Validamos la reserva antes de modificar datos.
    _reservasRepository.validarReserva(reserva);

    // Este método comprueba que todas sigan libres y después las ocupa.
    // No hace falta llamar antes a validarFranjasDisponibles por separado.
    _disponibilidadRepository.marcarOcupadas(lugarActual.id, franjas);
    _reservaCreada = _reservasRepository.agregarReserva(reserva);
    notifyListeners();
    return _reservaCreada!;
  }

  /// Notifica cuando cambia el usuario de la sesión.
  void _notificarCambioSesion() {
    notifyListeners();
  }

  @override
  void dispose() {
    _sesionViewModel.removeListener(_notificarCambioSesion);
    super.dispose();
  }
}
