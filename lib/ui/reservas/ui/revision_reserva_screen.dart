import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';
import '../../../domain/models/franja_disponibilidad.dart';
import '../../../utils/formato_utils.dart';
import '../../core/ui/textos/datos_contacto.dart';
import '../../core/ui/estructura/fondo_con_imagen.dart';
import '../../core/ui/estructura/pantalla_error.dart';
import '../../core/ui/estructura/snack_bar.dart';
import '../../core/ui/estructura/tarjeta_seccion.dart';
import '../view_models/nueva_reserva_view_model.dart';
import 'widgets/fila_importe.dart';

/// Revisa el borrador completo antes de guardarlo en el repositorio.
class RevisionReservaScreen extends StatefulWidget {
  const RevisionReservaScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final NuevaReservaViewModel viewModel;
  final AppDependencies dependencias;

  @override
  State<RevisionReservaScreen> createState() => _RevisionReservaScreenState();
}

class _RevisionReservaScreenState extends State<RevisionReservaScreen> {
  bool _confirmando = false;

  Future<void> _confirmarReserva() async {
    if (_confirmando) return;

    if (!widget.dependencias.sesionViewModel.haySesion ||
        !widget.viewModel.puedeConfirmar) {
      mostrarSnackBar(
        context,
        'Revisa los datos: la disponibilidad o la sesión pueden haber cambiado.',
      );
      return;
    }

    setState(() => _confirmando = true);

    try {
      // El ViewModel vuelve a validar la sesión, los datos, el precio y la
      // disponibilidad antes de crear una única reserva confirmada.
      final reserva = widget.viewModel.confirmar();
      widget.dependencias.misReservasViewModel.notificarCambios();

      if (!mounted) return;
      // go sustituye el recorrido de edición: Atrás no vuelve a revisión.
      context.go(Rutas.reserva(reserva.id));
    } catch (error) {
      if (!mounted) return;
      setState(() => _confirmando = false);
      mostrarSnackBar(context, 'No se pudo confirmar la reserva: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = widget.viewModel;
    final lugar = viewModel.lugar;
    final espacio = viewModel.espacio;

    if (lugar == null || espacio == null) {
      return PantallaError(
        titulo: 'Revisión no disponible',
        mensaje: 'No se ha encontrado el borrador de reserva.',
        textoBoton: 'Volver al catálogo',
        onPressed: () => context.go(Rutas.espacios),
      );
    }

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final horarios = viewModel.todasLasFranjasSeleccionadas;
        final cantidadDias = viewModel.fechasSeleccionadas.length;
        final puedeConfirmar = viewModel.puedeConfirmar && !_confirmando;

        return Scaffold(
          appBar: AppBar(title: const Text('Revisar reserva')),
          body: FondoConImagen(
            imagenFondo: 'assets/images/Mapa_Kalos3.png',
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      children: [
                        const Icon(Icons.fact_check_outlined, size: 46),
                        const SizedBox(height: 10),
                        Text(
                          'Revisa los datos antes de confirmar',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'La reserva todavía no se ha guardado. Puedes volver al formulario para corregir cualquier dato.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                TarjetaSeccion(
                  titulo: 'Espacio y lugar',
                  icono: Icons.location_city_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FilaRevision(
                            etiqueta: 'Espacio',
                            valor: espacio.nombre,
                          ),
                          _FilaRevision(
                            etiqueta: 'Lugar',
                            valor: lugar.nombre,
                          ),
                          _FilaRevision(
                            etiqueta: 'Ubicación',
                            valor: espacio.ubicacion,
                          ),
                          _FilaRevision(
                            etiqueta: 'Aforo máximo',
                            valor: '${lugar.aforo} personas',
                          ),
                          _FilaRevision(
                            etiqueta: 'Tarifa por hora',
                            valor: formatearPrecio(
                              lugar.precioHoraCentimos,
                              lugar.moneda,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TarjetaSeccion(
                  titulo: 'Datos de la reserva',
                  icono: Icons.event_note_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _FilaRevision(
                            etiqueta: 'Actividad',
                            valor: viewModel.actividad ?? 'Sin seleccionar',
                          ),
                          _FilaRevision(
                            etiqueta: 'Asistentes',
                            valor: '${viewModel.asistentes}',
                          ),
                          const Divider(height: 22),
                          const Text(
                            'Fechas y horarios',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          if (horarios.isEmpty)
                            const Text('No hay horarios seleccionados.')
                          else
                            ...horarios.map(
                              (horario) => _FilaHorario(horario: horario),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            '$cantidadDias ${cantidadDias == 1 ? 'día' : 'días'} · ${viewModel.horasTotales} ${viewModel.horasTotales == 1 ? 'hora' : 'horas'} en total',
                            style: Theme.of(context).textTheme.bodySmall,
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
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: viewModel.serviciosSeleccionados.isEmpty
                          ? const Text('No se han seleccionado extras.')
                          : Column(
                              children: viewModel.serviciosSeleccionados
                                  .map(
                                    (servicio) => _FilaRevision(
                                      etiqueta: servicio.nombre,
                                      valor: formatearPrecio(
                                        servicio.precioCentimos,
                                        lugar.moneda,
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),
                ),
                TarjetaSeccion(
                  titulo: 'Persona de contacto',
                  icono: Icons.contact_phone_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: DatosContacto(contacto: espacio.contacto),
                    ),
                  ),
                ),
                TarjetaSeccion(
                  titulo: 'Desglose del precio',
                  icono: Icons.receipt_long_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          FilaImporte(
                            concepto: 'Alquiler (${viewModel.horasTotales} h)',
                            importe: formatearPrecio(
                              viewModel.precioBaseCentimos,
                              lugar.moneda,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilaImporte(
                            concepto: 'Extras (una vez por reserva)',
                            importe: formatearPrecio(
                              viewModel.precioServiciosCentimos,
                              lugar.moneda,
                            ),
                          ),
                          const Divider(height: 22),
                          FilaImporte(
                            concepto: 'Total',
                            importe: formatearPrecio(
                              viewModel.precioTotalCentimos,
                              lugar.moneda,
                            ),
                            destacado: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: puedeConfirmar ? _confirmarReserva : null,
                  icon: _confirmando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_circle_outline),
                  label: Text(
                    _confirmando ? 'Confirmando…' : 'Confirmar reserva',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _confirmando ? null : () => context.pop(),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Volver a editar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FilaRevision extends StatelessWidget {
  const _FilaRevision({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaHorario extends StatelessWidget {
  const _FilaHorario({required this.horario});

  final FranjaDisponibilidad horario;

  @override
  Widget build(BuildContext context) {
    final duracion = horario.fin.difference(horario.inicio).inMinutes ~/ 60;
    return _FilaRevision(
      etiqueta: formatearFecha(horario.inicio),
      valor: '${formatearHora(horario.inicio)} – ${formatearHora(horario.fin)} ($duracion h)',
    );
  }
}