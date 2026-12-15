import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';
import '../../../utils/formato_utils.dart';
import '../../core/ui/textos/datos_contacto.dart';
import '../../core/ui/estructura/dialogo_confirmacion.dart';
import '../../core/ui/estructura/fondo_con_imagen.dart';
import '../../core/ui/estructura/pantalla_error.dart';
import '../../core/ui/estructura/snack_bar.dart';
import '../../core/ui/estructura/tarjeta_seccion.dart';
import '../view_models/nueva_reserva_view_model.dart';
import 'widgets/resumen_lugar_reserva.dart';
import 'widgets/selector_asistentes.dart';
import 'widgets/fila_importe.dart';

/// Formulario de una reserva. Los datos se mantienen como borrador hasta
/// completar la pantalla de revisión y confirmar definitivamente.
class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final NuevaReservaViewModel viewModel;
  final AppDependencies dependencias;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  final _formKey = GlobalKey<FormState>();
  late final NuevaReservaViewModel _viewModel;
  late final int _asistentesIniciales;
  bool _asistentesTextoModificado = false;
  int _versionResetAsistentes = 0;
  bool _mostrandoDialogo = false;

  bool get _tieneCambios =>
      _viewModel.tieneCambios || _asistentesTextoModificado;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    _asistentesIniciales = _viewModel.asistentes;
  }

  @override
  void dispose() {
    // AppDependencies es el propietario del borrador compartido entre el
    // formulario y la revisión. Al salir definitivamente, se descarta.
    widget.dependencias.limpiarBorradorReserva(_viewModel);
    super.dispose();
  }

  Future<void> _abandonarFormulario() async {
    if (_mostrandoDialogo) return;

    if (_tieneCambios) {
      _mostrandoDialogo = true;
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Descartar reserva',
        mensaje:
            'Se perderán los datos de esta reserva. Todavía no se ha guardado.',
        textoConfirmar: 'Descartar reserva',
      );
      _mostrandoDialogo = false;
      if (!mounted || !confirmado) return;
    }

    final espacioId = _viewModel.espacioId;
    if (espacioId != null) context.go(Rutas.espacio(espacioId));
  }

  Future<void> _limpiarFormulario() async {
    if (_tieneCambios) {
      final confirmado = await mostrarDialogoConfirmacion(
        context,
        titulo: 'Limpiar reserva',
        mensaje:
            'Se restablecerán la actividad, los horarios, los asistentes y los extras.',
        textoConfirmar: 'Limpiar',
      );
      if (!confirmado || !mounted) return;
    }

    _viewModel.limpiar();
    _asistentesTextoModificado = false;
    _versionResetAsistentes++;
    _formKey.currentState?.reset();
  }

  void _continuarConRevision(Espacio espacio, Lugar lugar) {
    final formularioValido = _formKey.currentState?.validate() ?? false;
    if (!formularioValido) return;

    if (!_viewModel.sesionValida) {
      mostrarSnackBar(
        context,
        'La sesión ha cambiado. Vuelve a iniciar sesión para continuar.',
      );
      return;
    }

    final errorDisponibilidad = _viewModel.validarDisponibilidad();
    if (errorDisponibilidad != null) {
      mostrarSnackBar(context, errorDisponibilidad);
      return;
    }

    context.push(
      Rutas.revisionReserva(espacio.id, lugarId: lugar.id),
    );
  }

  Widget _textoError(BuildContext context, String? mensaje) {
    if (mensaje == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          mensaje,
          style: TextStyle(
            color: Theme.of(context).colorScheme.error,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Lugar? lugar = _viewModel.lugar;
    final Espacio? espacio = _viewModel.espacio;

    if (lugar == null || espacio == null) {
      return PantallaError(
        titulo: 'Lugar no encontrado',
        mensaje: 'No se ha encontrado el lugar solicitado.',
        textoBoton: 'Volver al catálogo',
        onPressed: () => context.go(Rutas.espacios),
      );
    }

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final fechasSeleccionadas = _viewModel.fechasSeleccionadas;
        final cantidadDias = fechasSeleccionadas.length;
        final unidadDias = cantidadDias == 1 ? 'día' : 'días';

        return PopScope<Object?>(
          canPop: !_tieneCambios,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _abandonarFormulario();
          },
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Nueva reserva'),
              leading: IconButton(
                tooltip: 'Volver al espacio',
                onPressed: _abandonarFormulario,
                icon: const Icon(Icons.arrow_back),
              ),
              actions: [
                IconButton(
                  tooltip: 'Limpiar formulario',
                  onPressed: _limpiarFormulario,
                  icon: const Icon(Icons.cleaning_services_outlined),
                ),
              ],
            ),
            body: FondoConImagen(
              imagenFondo: 'assets/images/Mapa_Kalos3.png',
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    ResumenLugarReserva(espacio: espacio, lugar: lugar),
                    TarjetaSeccion(
                      titulo: 'Datos de la reserva',
                      icono: Icons.event_note_outlined,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              if (lugar.actividades.isEmpty)
                                FormField<String>(
                                  validator: (_) =>
                                      _viewModel.validarActividad(null),
                                  builder: (campo) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Este lugar no tiene actividades configuradas.',
                                      ),
                                      _textoError(context, campo.errorText),
                                    ],
                                  ),
                                )
                              else
                                DropdownButtonFormField<String>(
                                  initialValue: _viewModel.actividad,
                                  decoration: const InputDecoration(
                                    labelText: 'Actividad',
                                    prefixIcon: Icon(Icons.event_outlined),
                                  ),
                                  items: lugar.actividades.map((actividad) {
                                    return DropdownMenuItem(
                                      value: actividad,
                                      child: Text(actividad),
                                    );
                                  }).toList(),
                                  validator: _viewModel.validarActividad,
                                  onChanged: _viewModel.cambiarActividad,
                                ),
                              const SizedBox(height: 18),
                              FormField<String>(
                                initialValue: 'horarios',
                                validator: (_) => _viewModel.validarHorarios(),
                                builder: (campo) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Días de la reserva',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: _viewModel.diasDisponibles.map((dia) {
                                          final franjasLibres = _viewModel
                                              .franjasDisponiblesPara(dia.fecha);
                                          final seleccionada = _viewModel
                                              .fechaSeleccionada(dia.fecha);
                                          return FilterChip(
                                            label: Text(
                                              '${formatearDiaFecha(dia.fecha)} '
                                              '(${franjasLibres.length} franjas libres)',
                                            ),
                                            selected: seleccionada,
                                            onSelected:
                                                !seleccionada && franjasLibres.isEmpty
                                                ? null
                                                : (valor) {
                                                    _viewModel.alternarFecha(
                                                      dia.fecha,
                                                      valor,
                                                    );
                                                    campo.didChange(
                                                      DateTime.now()
                                                          .toIso8601String(),
                                                    );
                                                  },
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 12),
                                      if (fechasSeleccionadas.isEmpty)
                                        const Text(
                                          'Selecciona al menos un día con horarios disponibles.',
                                        ),
                                      ...fechasSeleccionadas.map((fecha) {
                                        final franjas = _viewModel
                                            .franjasDisponiblesPara(fecha);
                                        final seleccionadas = _viewModel
                                            .franjasSeleccionadasPara(fecha);
                                        final horasDelDia = _viewModel
                                            .horasSeleccionadasPara(fecha);
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: Card(
                                            child: Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    formatearDiaFecha(fecha),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  const Text(
                                                    'Selecciona uno o varios horarios:',
                                                  ),
                                                  const SizedBox(height: 8),
                                                  if (franjas.isEmpty)
                                                    const Text(
                                                      'Ya no hay horarios disponibles para esta fecha. Desmárcala y selecciona otro día.',
                                                    )
                                                  else
                                                    Wrap(
                                                      spacing: 8,
                                                      runSpacing: 8,
                                                      children: franjas.map((franja) {
                                                        final seleccionada =
                                                            _viewModel
                                                                .estaFranjaSeleccionada(
                                                                  fecha,
                                                                  franja,
                                                                );
                                                        final duracion = franja
                                                                .fin
                                                                .difference(
                                                                  franja.inicio,
                                                                )
                                                                .inMinutes ~/
                                                            60;
                                                        return FilterChip(
                                                          selected: seleccionada,
                                                          label: Text(
                                                            '${formatearHora(franja.inicio)} – '
                                                            '${formatearHora(franja.fin)} ($duracion h)',
                                                          ),
                                                          onSelected: (valor) {
                                                            _viewModel
                                                                .alternarFranja(
                                                                  fecha,
                                                                  franja,
                                                                  valor,
                                                                );
                                                            campo.didChange(
                                                              DateTime.now()
                                                                  .toIso8601String(),
                                                            );
                                                          },
                                                        );
                                                      }).toList(),
                                                    ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    '${seleccionadas.length} '
                                                    '${seleccionadas.length == 1 ? 'franja seleccionada' : 'franjas seleccionadas'} · $horasDelDia h',
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        );
                                      }),
                                      _textoError(context, campo.errorText),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 18),
                              SelectorAsistentes(
                                key: ValueKey(_versionResetAsistentes),
                                asistentes: _viewModel.asistentes,
                                aforoMaximo: lugar.aforo,
                                valorInicial: _asistentesIniciales,
                                validator: _viewModel.validarAsistentes,
                                onChanged: _viewModel.cambiarAsistentes,
                                onDirtyChanged: (hayCambios) {
                                  if (_asistentesTextoModificado != hayCambios) {
                                    setState(() {
                                      _asistentesTextoModificado = hayCambios;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    TarjetaSeccion(
                      titulo: 'Servicios adicionales',
                      icono: Icons.add_circle_outline,
                      child: Card(
                        child: lugar.serviciosDisponibles.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Este lugar no dispone de servicios adicionales.',
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: FormField<List<String>>(
                                  initialValue: const [],
                                  validator: (_) => _viewModel.validarExtras(),
                                  builder: (campo) {
                                    return Column(
                                      children: [
                                        ...lugar.serviciosDisponibles.map((servicio) {
                                          final seleccionado = _viewModel
                                              .serviciosSeleccionados
                                              .any((elemento) =>
                                                  elemento.id == servicio.id);
                                          return CheckboxListTile(
                                            value: seleccionado,
                                            onChanged: (valor) {
                                              _viewModel.alternarServicio(
                                                servicio.id,
                                                valor ?? false,
                                              );
                                              campo.didChange(
                                                _viewModel.serviciosSeleccionados
                                                    .map((elemento) => elemento.id)
                                                    .toList(),
                                              );
                                            },
                                            title: Text(servicio.nombre),
                                            subtitle: Text(servicio.descripcion),
                                            secondary: Text(
                                              '${formatearPrecio(servicio.precioCentimos, lugar.moneda)} / reserva',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            controlAffinity:
                                                ListTileControlAffinity.leading,
                                          );
                                        }),
                                        _textoError(context, campo.errorText),
                                      ],
                                    );
                                  },
                                ),
                              ),
                      ),
                    ),
                    TarjetaSeccion(
                      titulo: 'Estimación del precio',
                      icono: Icons.receipt_long_outlined,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              FilaImporte(
                                concepto:
                                    'Alquiler ($cantidadDias $unidadDias, ${_viewModel.horasTotales} h en total)',
                                importe: formatearPrecio(
                                  _viewModel.precioBaseCentimos,
                                  lugar.moneda,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._viewModel.serviciosSeleccionados.map((servicio) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: FilaImporte(
                                    concepto: servicio.nombre,
                                    importe: formatearPrecio(
                                      servicio.precioCentimos,
                                      lugar.moneda,
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                              FilaImporte(
                                concepto: 'Subtotal extras',
                                importe: formatearPrecio(
                                  _viewModel.precioServiciosCentimos,
                                  lugar.moneda,
                                ),
                              ),
                              const Divider(height: 22),
                              FilaImporte(
                                concepto: 'Total estimado',
                                importe: formatearPrecio(
                                  _viewModel.precioTotalCentimos,
                                  lugar.moneda,
                                ),
                                destacado: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                      child: Text(
                        'Importe orientativo. Se comprobará de nuevo antes de guardar la reserva.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    TarjetaSeccion(
                      titulo: 'Contacto del espacio',
                      icono: Icons.contact_phone_outlined,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: DatosContacto(contacto: espacio.contacto),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: () => _continuarConRevision(espacio, lugar),
                      icon: const Icon(Icons.fact_check_outlined),
                      label: const Text('Continuar con la revisión'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _abandonarFormulario,
                      child: const Text('Volver al espacio'),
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