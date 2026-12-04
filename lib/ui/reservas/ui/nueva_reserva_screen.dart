import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/datos_contacto.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/nueva_reserva_screen_widgets/resumen_lugar_reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/nueva_reserva_screen_widgets/selector_asistentes.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/widgets/fila_importe.dart';

import '../../../app_dependencies.dart';
import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';
import '../../../domain/models/reserva.dart';

import 'confirmacion_reserva_screen.dart';
import '../view_models/confirmacion_reserva_view_model.dart';

import '../../../domain/models/franja_disponibilidad.dart';
import '../../../ui/core/ui/tarjeta_seccion.dart';
import '../../../utils/formato_utils.dart';
import '../view_models/nueva_reserva_view_model.dart';

/// Formulario de una reserva de demostración.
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
  late final NuevaReservaViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Lugar? lugar = _viewModel.lugar;
    final Espacio? espacio = _viewModel.espacio;

    if (lugar == null || espacio == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nueva reserva')),
        body: const Center(child: Text('No se ha encontrado el lugar.')),
      );
    }

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(title: const Text('Nueva reserva')),
          body: FondoConImagen(
            imagenFondo: "assets/images/Mapa_Kalos3.png",
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Resumen del lugar que se va a reservar.
                ResumenLugarReserva(espacio: espacio, lugar: lugar),

                TarjetaSeccion(
                  titulo: 'Datos de la reserva',
                  icono: Icons.event_note_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Actividades admitidas por el lugar.
                          if (lugar.actividades.isEmpty)
                            const Text(
                              'Este lugar no tiene actividades configuradas.',
                            )
                          else
                            DropdownButtonFormField<String>(
                              value: _viewModel.actividad,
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
                              onChanged: _viewModel.cambiarActividad,
                            ),

                          const SizedBox(height: 14),

                          // Fecha: solo se ofrecen los siete días disponibles.
                          DropdownButtonFormField<DateTime>(
                            value: _viewModel.fecha,
                            decoration: const InputDecoration(
                              labelText: 'Día de la reserva',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            items: _viewModel.diasDisponibles.map((dia) {
                              return DropdownMenuItem(
                                value: normalizarFecha(dia.fecha),
                                child: Text(formatearDiaFecha(dia.fecha)),
                              );
                            }).toList(),
                            onChanged: (fecha) {
                              if (fecha != null) {
                                _viewModel.cambiarFecha(fecha);
                              }
                            },
                          ),

                          const SizedBox(height: 14),

                          // Hora: solo se pueden seleccionar franjas libres.
                          DropdownButtonFormField<FranjaDisponibilidad>(
                            value: _viewModel.franja,
                            decoration: const InputDecoration(
                              labelText: 'Horario disponible',
                              prefixIcon: Icon(Icons.access_time_outlined),
                            ),
                            items: _viewModel.franjasDelDia
                                .where((franja) => franja.disponible)
                                .map((franja) {
                                  return DropdownMenuItem(
                                    value: franja,
                                    child: Text(
                                      '${formatearHora(franja.inicio)} – '
                                      '${formatearHora(franja.fin)}',
                                    ),
                                  );
                                })
                                .toList(),
                            onChanged: _viewModel.cambiarFranja,
                          ),

                          const SizedBox(height: 18),

                          // Control del número de asistentes.
                          SelectorAsistentes(
                            asistentes: _viewModel.asistentes,
                            aforoMaximo: lugar.aforo,
                            onChanged: _viewModel.cambiarAsistentes,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Servicios adicionales propios del lugar.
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
                        : Column(
                            children: lugar.serviciosDisponibles.map((
                              servicio,
                            ) {
                              final seleccionado = _viewModel
                                  .serviciosSeleccionados
                                  .any(
                                    (elemento) => elemento.id == servicio.id,
                                  );

                              return CheckboxListTile(
                                value: seleccionado,
                                onChanged: (valor) {
                                  _viewModel.alternarServicio(
                                    servicio.id,
                                    valor ?? false,
                                  );
                                },
                                title: Text(servicio.nombre),
                                subtitle: Text(servicio.descripcion),
                                secondary: Text(
                                  formatearPrecio(
                                    servicio.precioCentimos,
                                    lugar.moneda,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              );
                            }).toList(),
                          ),
                  ),
                ),

                // Desglose del precio calculado para el lugar.
                TarjetaSeccion(
                  titulo: 'Desglose del precio',
                  icono: Icons.receipt_long_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          FilaImporte(
                            concepto: 'Alquiler (${_viewModel.horasReserva} h)',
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

                          const Divider(height: 22),

                          FilaImporte(
                            concepto: 'Total',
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

                // El contacto sigue perteneciendo al espacio general.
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
                  onPressed: _viewModel.puedeConfirmar
                      ? () {
                          // Creamos y guardamos la reserva.
                          final Reserva reserva = _viewModel.confirmar();

                          // Preparamos la pantalla de confirmación.
                          final viewModel = ConfirmacionReservaViewModel(
                            reserva: reserva,
                          );

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ConfirmacionReservaScreen(
                                viewModel: viewModel,
                                dependencias: widget.dependencias,
                              ),
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Confirmar reserva'),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }
}
