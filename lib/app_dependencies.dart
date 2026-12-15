import 'data/repositories/comentarios_repository.dart';
import 'data/repositories/disponibilidad_repository.dart';
import 'data/repositories/espacios_repository.dart';
import 'data/repositories/reservas_repository.dart';
import 'data/repositories/usuarios_repository.dart';
import 'data/services/datos_demo.dart';
import 'data/services/datos_simulados_service.dart';
import 'ui/espacios/view_models/detalle_espacio_view_model.dart';
import 'ui/reservas/view_models/confirmacion_reserva_view_model.dart';
import 'ui/reservas/view_models/nueva_reserva_view_model.dart';
import 'ui/espacios/view_models/espacios_view_model.dart';
import 'ui/perfil/view_models/perfil_view_model.dart';
import 'ui/reservas/view_models/mis_reservas_view_model.dart';
import 'ui/acceso/view_models/login_view_model.dart';
import 'ui/core/view_models/sesion_view_model.dart';
import 'ui/acceso/view_models/registro_view_model.dart';

/// Construye las dependencias de la aplicación en un único punto.
/// Así evitamos crear servicios y repositorios dentro de las pantallas.
class AppDependencies {
  AppDependencies() {
    // El servicio utiliza las listas DTO definidas en datos_demo.dart.
    final service = DatosSimuladosService(
      espacios: espaciosDemo,
      reservas: reservasDemo,
      usuarios: usuariosDemo,
      comentarios: comentariosDemo,
      disponibilidad: disponibilidadDemo,
    );

    // Creamos primero los repositorios que no dependen de otros repositorios.
    espaciosRepository = EspaciosRepository(service: service);
    usuariosRepository = UsuariosRepository(service: service);

    sesionViewModel = SesionViewModel();

    // Después creamos los repositorios que necesitan resolver relaciones.
    reservasRepository = ReservasRepository(
      service: service,
      espaciosRepository: espaciosRepository,
      usuariosRepository: usuariosRepository,
    );
    comentariosRepository = ComentariosRepository(
      service: service,
      espaciosRepository: espaciosRepository,
      usuariosRepository: usuariosRepository,
    );
    disponibilidadRepository = DisponibilidadRepository(
      service: service,
      espaciosRepository: espaciosRepository,
    );

    // Creamos los ViewModels compartidos por las pantallas principales.
    espaciosViewModel = EspaciosViewModel(repository: espaciosRepository);
    perfilViewModel = PerfilViewModel(sesionViewModel: sesionViewModel);
    misReservasViewModel = MisReservasViewModel(
      repository: reservasRepository,
      sesionViewModel: sesionViewModel,
    );
  }

  late final EspaciosRepository espaciosRepository;
  late final UsuariosRepository usuariosRepository;
  late final ReservasRepository reservasRepository;
  late final ComentariosRepository comentariosRepository;
  late final DisponibilidadRepository disponibilidadRepository;

  late final SesionViewModel sesionViewModel;
  late final EspaciosViewModel espaciosViewModel;
  late final PerfilViewModel perfilViewModel;
  late final MisReservasViewModel misReservasViewModel;

  //Apartir de aqui analizar mejor
  NuevaReservaViewModel? _borradorReservaActivo;

  /// Crea el ViewModel del formulario de acceso.
  LoginViewModel crearLoginViewModel({
    String nombreInicial = '',
    String correoInicial = '',
  }) {
    return LoginViewModel(
      usuariosRepository: usuariosRepository,
      sesionViewModel: sesionViewModel,
      nombreInicial: nombreInicial,
      correoInicial: correoInicial,
    );
  }

  /// Crea el ViewModel del formulario de registro.
  RegistroViewModel crearRegistroViewModel() {
    return RegistroViewModel(usuariosRepository: usuariosRepository);
  }

  /// Crea un ViewModel nuevo para consultar el detalle de un espacio.
  DetalleEspacioViewModel crearDetalleEspacioViewModel({
    required String espacioId,
  }) {
    return DetalleEspacioViewModel(
      espacioId: espacioId,
      espaciosRepository: espaciosRepository,
      comentariosRepository: comentariosRepository,
      disponibilidadRepository: disponibilidadRepository,
      sesionViewModel: sesionViewModel,
    );
  }

  /// Devuelve el borrador activo del mismo lugar y usuario o crea uno nuevo.
  /// Formulario y revisión comparten así una única instancia del ViewModel.
  NuevaReservaViewModel obtenerOCrearBorradorReserva({
    required String lugarId,
  }) {
    final usuarioId = sesionViewModel.usuarioActual?.id;
    if (usuarioId == null) {
      throw StateError('Se necesita una sesión para crear una reserva.');
    }

    final borradorActual = _borradorReservaActivo;
    if (borradorActual != null &&
        borradorActual.lugarId == lugarId &&
        borradorActual.usuarioIdBorrador == usuarioId &&
        !borradorActual.reservaCreada) {
      return borradorActual;
    }

    limpiarBorradorReserva();
    _borradorReservaActivo = NuevaReservaViewModel(
      lugarId: lugarId,
      espaciosRepository: espaciosRepository,
      sesionViewModel: sesionViewModel,
      reservasRepository: reservasRepository,
      disponibilidadRepository: disponibilidadRepository,
    );
    return _borradorReservaActivo!;
  }

  /// Comprueba que exista un borrador del espacio y usuario solicitados.
  bool tieneBorradorReservaValido({
    required String espacioId,
    required String lugarId,
  }) {
    final borrador = _borradorReservaActivo;
    return borrador != null &&
        borrador.espacioId == espacioId &&
        borrador.lugarId == lugarId &&
        borrador.usuarioIdBorrador == sesionViewModel.usuarioActual?.id &&
        !borrador.reservaCreada;
  }

  /// Descarta el borrador activo. Si se indica un ViewModel, solo se elimina
  /// cuando coincide con el borrador compartido actual.
  void limpiarBorradorReserva([NuevaReservaViewModel? borrador]) {
    final actual = _borradorReservaActivo;
    if (actual == null) return;
    if (borrador != null && !identical(actual, borrador)) return;

    _borradorReservaActivo = null;
    actual.dispose();
  }

  /// Crea el ViewModel de lectura para la confirmación de una reserva.
  ConfirmacionReservaViewModel crearConfirmacionReservaViewModel({
    required String reservaId,
    required String usuarioId,
  }) {
    return ConfirmacionReservaViewModel(
      reservaId: reservaId,
      usuarioId: usuarioId,
      repository: reservasRepository,
    );
  }
}
