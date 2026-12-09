import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/pantalla_error.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/widgets/fila_importe.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../view_models/confirmacion_reserva_view_model.dart';
import '../../../domain/models/reserva.dart';
import 'widgets/etiqueta_estado_reserva.dart';
import '../../core/ui/textos/fila_informacion.dart';
import '../../core/ui/estructura/tarjeta_seccion.dart';
import '../../../utils/formato_utils.dart';

/// Pantalla que resume una reserva, que puede contener varios días.
class ConfirmacionReservaScreen extends StatelessWidget {
  const ConfirmacionReservaScreen({super.key, required this.viewModel});

  final ConfirmacionReservaViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final reserva = viewModel.reserva;

    if (reserva == null) {
      return PantallaError(
        titulo: 'Reserva no disponible',
        mensaje: 'No podemos mostrar la información de esta reserva.',
        textoBoton: 'Volver al catálogo',
        onPressed: () => context.go(Rutas.espacios),
      );
    }

    final cantidadDias = reserva.diasReservados;

    return Scaffold(
      appBar: AppBar(title: const Text('Confirmación de reserva')),
      body: FondoConImagen(
        imagenFondo: 'assets/images/Mapa_Kalos3.png',
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 58,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      reserva.estado == EstadoReserva.confirmada
                          ? 'Reserva confirmada'
                          : 'Reserva registrada',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      reserva.estado == EstadoReserva.confirmada
                          ? 'Tu reserva se ha guardado correctamente.'
                          : 'La solicitud se ha añadido a tus reservas de demostración.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    EtiquetaEstadoReserva(estado: reserva.estado),
                    const SizedBox(height: 8),
                    Text(
                      'Referencia: ${reserva.id}',
                      textAlign: TextAlign.center,
                    ),
                  ],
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
                    children: [
                      FilaInformacion(
                        icono: Icons.meeting_room_outlined,
                        etiqueta: 'Lugar reservado',
                        valor: reserva.lugar.nombre,
                      ),
                      FilaInformacion(
                        icono: Icons.location_city_outlined,
                        etiqueta: 'Espacio',
                        valor: reserva.espacio.nombre,
                      ),
                      FilaInformacion(
                        icono: Icons.location_on_outlined,
                        etiqueta: 'Ubicación',
                        valor: reserva.espacio.ubicacion,
                      ),
                      FilaInformacion(
                        icono: Icons.event_outlined,
                        etiqueta: 'Actividad',
                        valor: reserva.actividad,
                      ),
                      const Divider(height: 22),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Días y horarios',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ...reserva.horarios.map((horario) {
                        final duracion = horario.duracion.inMinutes ~/ 60;

                        return FilaInformacion(
                          icono: Icons.calendar_today_outlined,
                          etiqueta: formatearFecha(horario.inicio),
                          valor:
                              '${formatearHora(horario.inicio)} – '
                              '${formatearHora(horario.fin)} ($duracion h)',
                        );
                      }),
                      FilaInformacion(
                        icono: Icons.people_outline,
                        etiqueta: 'Asistentes por día',
                        valor: '${reserva.asistentes}',
                      ),
                      FilaInformacion(
                        icono: Icons.person_outline,
                        etiqueta: 'Usuario',
                        valor: reserva.usuario.nombre,
                      ),
                    ],
                  ),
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
                        concepto:
                            'Alquiler (${viewModel.horasTotales} h en $cantidadDias '
                            '${cantidadDias == 1 ? 'día' : 'días'})',
                        importe: formatearPrecio(
                          viewModel.importeAlquilerCentimos,
                          reserva.moneda,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...reserva.serviciosContratados.map((servicio) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: FilaImporte(
                            concepto: servicio.nombre,
                            importe: formatearPrecio(
                              servicio.precioCentimos,
                              reserva.moneda,
                            ),
                          ),
                        );
                      }),
                      const Divider(height: 22),
                      FilaImporte(
                        concepto: 'Total',
                        importe: formatearPrecio(
                          viewModel.precioTotalCentimos,
                          reserva.moneda,
                        ),
                        destacado: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: () {
                context.go(Rutas.reservas);
              },
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('Ver mis reservas'),
            ),

            TextButton(
              onPressed: () {
                context.go(Rutas.espacios);
              },
              child: const Text('Volver al catálogo'),
            ),
          ],
        ),
      ),
    );
  }
}
