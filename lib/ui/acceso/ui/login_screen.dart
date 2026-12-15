import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';
import '../../core/ui/estructura/dialogo_confirmacion.dart';
import '../../../routing/redireccion_sesion.dart';
import '../view_models/login_view_model.dart';
import 'widgets/contenedor_con_fondo.dart';
import 'widgets/encabezado_acceso.dart';

/// Pantalla de acceso a la aplicación.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.dependencias,
    this.nombreInicial = '',
    this.correoInicial = '',
    this.cuentaCreada = false,
    this.destinoPendiente,
  });
  //Refactorizar para que solo reciba viewmodel
  final AppDependencies dependencias;
  final String nombreInicial;
  final String correoInicial;
  final bool cuentaCreada;
  final String? destinoPendiente;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  late final LoginViewModel _viewModel;
  late final TextEditingController _nombreController;
  late final TextEditingController _correoController;
  bool _mostrandoDialogo = false;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.dependencias.crearLoginViewModel(
      nombreInicial: widget.nombreInicial,
      correoInicial: widget.correoInicial,
    );
    _nombreController = TextEditingController(text: widget.nombreInicial);
    _correoController = TextEditingController(text: widget.correoInicial);
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _iniciarSesion() {
    final formularioValido = _formKey.currentState?.validate() ?? false;
    if (!formularioValido) return;

    final accesoCorrecto = _viewModel.iniciarSesion();
    if (!accesoCorrecto || !mounted) return;

    // Solo después de validar el usuario se recupera el destino protegido.
    final destino = esDestinoInternoPermitido(widget.destinoPendiente)
        ? widget.destinoPendiente!
        : Rutas.espacios;
    context.go(destino);
  }

  void _abrirRegistro() {
    context.push(Rutas.registroConDestino(widget.destinoPendiente));
  }

  Future<void> _irAlCatalogo() async {
    if (_viewModel.tieneCambios) {
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Descartar cambios',
        mensaje:
            'Se eliminarán los datos introducidos en el formulario de acceso.',
        textoConfirmar: 'Explorar espacios',
      );
      if (!confirmado || !mounted) return;
    }

    context.go(Rutas.espacios);
  }

  Future<void> _limpiarFormulario() async {
    if (_viewModel.tieneCambios) {
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Limpiar formulario',
        mensaje: 'Se eliminarán el nombre y el correo introducidos.',
        textoConfirmar: 'Limpiar',
      );
      if (!confirmado || !mounted) return;
    }

    _nombreController.clear();
    _correoController.clear();
    _viewModel.limpiar();
    _formKey.currentState?.reset();
  }

  Future<void> _confirmarSalida() async {
    //Control de errores por si se activa el pop varias veces o se activa por error
    if (_mostrandoDialogo || !_viewModel.tieneCambios) return;
    _mostrandoDialogo = true;

    //Muestra al usuario una pantalla de confirmacion que devolvera un true o false dependiendo de la eleccion del usuario
    final confirmado = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Descartar cambios',
      mensaje: 'Se perderán los datos introducidos en el formulario de acceso.',
      textoConfirmar: 'Descartar cambios',
    );
    //Mientras el usuario esta eligiendo la opcion cerramos la variable para que no salgan varias pantallas
    _mostrandoDialogo = false;
    //Si es falso seguira en la pantalla en caso contrario ira a espacios porque en este caso el pop solo se puede activar si va a espacios provocando que se ejecute el dispose y mate el estado de acceso
    if (!mounted || !confirmado) return;
    //Mounted es una especie de si ya no esta en el arbol de widgets

    // Si se abandona Acceso expresamente, se continúa en el catálogo público.
    context.go(Rutas.espacios);
  }

  @override
  Widget build(BuildContext context) {
    //Sirve para poder desplegar los errores si los datos no coinciden
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        return PopScope<Object?>(
          //Permite salir de la pantalla si los campos son iguales a los iniciales
          canPop: !_viewModel.tieneCambios,
          //En caso de que intente salir y canPop sea falso se ejecuta la funcion
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _confirmarSalida();
          },
          child: Scaffold(
            body: ContenedorAcceso(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    const EncabezadoAcceso(titulo: 'Inicia sesión'),
                    const SizedBox(height: 8),
                    const Text(
                      'Encuentra el espacio adecuado para tu actividad.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    //El viewmodel detecta si creo un usuario en registro y pone directamente tus datos con un aviso para iniciar sesion
                    if (widget.cuentaCreada) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Cuenta creada. Ya puedes iniciar sesión.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nombre completo',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      onChanged: _viewModel.cambiarNombre,
                      validator: _viewModel.validarNombre,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      onChanged: _viewModel.cambiarCorreo,
                      validator: _viewModel.validarCorreo,
                      onFieldSubmitted: (_) => _iniciarSesion(),
                    ),
                    const SizedBox(height: 12),
                    if (_viewModel.mensajeError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          _viewModel.mensajeError!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    FilledButton(
                      onPressed: _iniciarSesion,
                      child: const Text('Entrar'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _limpiarFormulario,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Limpiar'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _abrirRegistro,
                      child: const Text('¿No tienes cuenta? Regístrate'),
                    ),
                    TextButton(
                      onPressed: _irAlCatalogo,
                      child: const Text('Explorar espacios'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
