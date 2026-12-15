import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';
import '../../core/ui/estructura/dialogo_confirmacion.dart';
import '../view_models/registro_view_model.dart';
import 'widgets/contenedor_con_fondo.dart';
import 'widgets/encabezado_acceso.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({
    super.key,
    required this.dependencias,
    this.destinoPendiente,
  });

  final AppDependencies dependencias;
  final String? destinoPendiente;

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();

  late final RegistroViewModel _viewModel;
  late final TextEditingController _nombreController;
  late final TextEditingController _correoController;
  late final TextEditingController _confirmacionCorreoController;
  bool _mostrandoDialogo = false;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.dependencias.crearRegistroViewModel();
    _nombreController = TextEditingController();
    _correoController = TextEditingController();
    _confirmacionCorreoController = TextEditingController();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _confirmacionCorreoController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  void _registrar() {
    if (_enviando) return;
    final formularioValido = _formKey.currentState?.validate() ?? false;
    if (!formularioValido) return;

    setState(() => _enviando = true);
    final usuario = _viewModel.registrar();
    if (!mounted) return;

    if (usuario == null) {
      setState(() => _enviando = false);
      return;
    }

    // Volvemos a Acceso incluso cuando Registro se abrió mediante una URL
    // directa. El destino protegido se conserva hasta que el usuario acceda.
    context.go(
      Rutas.accesoConDatos(
        desde: widget.destinoPendiente,
        nombre: usuario.nombre,
        correo: usuario.correo,
        cuentaCreada: true,
      ),
    );
  }

  String? _validarConfirmacion(String? valor) {
    return _viewModel.validarConfirmacionCorreo(valor);
  }

  void _navegarAlAcceso() {
    context.go(Rutas.accesoConDatos(desde: widget.destinoPendiente));
  }

  Future<void> _volverAlLogin() async {
    if (_viewModel.tieneCambios) {
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Descartar cambios',
        mensaje: 'Se perderán los datos introducidos y no se creará la cuenta.',
        textoConfirmar: 'Descartar cambios',
      );
      if (!confirmado || !mounted) return;
    }
    _navegarAlAcceso();
  }

  Future<void> _limpiarFormulario() async {
    if (_viewModel.tieneCambios) {
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Limpiar formulario',
        mensaje: 'Se eliminarán los datos y la aceptación de condiciones.',
        textoConfirmar: 'Limpiar',
      );
      if (!confirmado || !mounted) return;
    }

    _nombreController.clear();
    _correoController.clear();
    _confirmacionCorreoController.clear();
    _viewModel.limpiar();
    _formKey.currentState?.reset();
  }

  Future<void> _confirmarSalida() async {
    if (_mostrandoDialogo || !_viewModel.tieneCambios) return;
    _mostrandoDialogo = true;

    final confirmado = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Descartar cambios',
      mensaje: 'Se perderán los datos del registro y no se creará la cuenta.',
      textoConfirmar: 'Descartar cambios',
    );

    _mostrandoDialogo = false;
    if (!mounted || !confirmado) return;
    _navegarAlAcceso();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        return PopScope<Object?>(
          canPop: !_viewModel.tieneCambios,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _confirmarSalida();
          },
          child: Scaffold(
            body: ContenedorAcceso(
              maxWidth: 460,
              paddingExterior: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    const EncabezadoAcceso(titulo: 'Crear cuenta'),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _nombreController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nombre y apellidos',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      onChanged: _viewModel.cambiarNombre,
                      validator: _viewModel.validarNombre,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _correoController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      onChanged: _viewModel.cambiarCorreo,
                      validator: _viewModel.validarCorreo,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmacionCorreoController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Confirmar correo electrónico',
                        prefixIcon: Icon(Icons.mark_email_read_outlined),
                      ),
                      onChanged: _viewModel.cambiarConfirmacionCorreo,
                      validator: _validarConfirmacion,
                    ),
                    const SizedBox(height: 14),
                    FormField<bool>(
                      initialValue: _viewModel.aceptaCondiciones,
                      validator: _viewModel.validarCondiciones,
                      builder: (field) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              controlAffinity: ListTileControlAffinity.leading,
                              value: field.value ?? false,
                              title: const Text('Acepto las condiciones de uso'),
                              onChanged: (valor) {
                                final aceptadas = valor ?? false;
                                field.didChange(aceptadas);
                                _viewModel.cambiarAceptaCondiciones(aceptadas);
                              },
                            ),
                            if (field.errorText != null)
                              Padding(
                                padding: const EdgeInsets.only(left: 12, bottom: 8),
                                child: Text(
                                  field.errorText!,
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    if (_viewModel.mensajeError != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          _viewModel.mensajeError!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _enviando ? null : _registrar,
                      child: Text(_enviando ? 'Creando cuenta…' : 'Crear cuenta'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _limpiarFormulario,
                      icon: const Icon(Icons.cleaning_services_outlined),
                      label: const Text('Limpiar'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _volverAlLogin,
                      child: const Text('Ya tengo una cuenta'),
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