import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/textos/datos_contacto.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/widgets/etiqueta_estado_reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/tarjeta_seccion.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Tarjeta que presenta una reserva completa, aunque incluya varios días.
class TarjetaReserva extends StatelessWidget {
  const TarjetaReserva({
    super.key,
    required this.reserva,
    required this.onVerDetalle,
    required this.onVerReserva,
    required this.onConfirmar,
  });

  final Reserva reserva;
  final VoidCallback onVerDetalle;
  final VoidCallback onVerReserva;
  final VoidCallback onConfirmar;

  @override
  Widget build(BuildContext context) {
    final cantidadDias = reserva.diasReservados;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    reserva.lugar.nombre,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                EtiquetaEstadoReserva(estado: reserva.estado),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              reserva.espacio.nombre,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),

            TarjetaSeccion(
              titulo: 'Detalles',
              child: Column(
                children: [
                  _FilaReserva(
                    etiqueta: 'Actividad',
                    valor: reserva.actividad,
                  ),
                  _FilaReserva(
                    etiqueta: 'Días reservados',
                    valor: '$cantidadDias ${cantidadDias == 1 ? 'día' : 'días'}',
                  ),
                  ...reserva.horarios.map((horario) {
                    return _FilaReserva(
                      etiqueta: formatearFecha(horario.inicio),
                      valor:
                          '${formatearHora(horario.inicio)} – '
                          '${formatearHora(horario.fin)}',
                    );
                  }),
                  _FilaReserva(
                    etiqueta: 'Asistentes por día',
                    valor: '${reserva.asistentes}',
                  ),
                  _FilaReserva(
                    etiqueta: 'Ubicación',
                    valor: reserva.espacio.ubicacion,
                  ),
                ],
              ),
            ),

            TarjetaSeccion(
              titulo: 'Servicios adicionales',
              child: reserva.serviciosContratados.isEmpty
                  ? const Text('Sin extras contratados.')
                  : Column(
                      children: reserva.serviciosContratados.map((servicio) {
                        return _FilaReserva(
                          etiqueta: servicio.nombre,
                          valor: formatearPrecio(
                            servicio.precioCentimos,
                            reserva.moneda,
                          ),
                        );
                      }).toList(),
                    ),
            ),

            TarjetaSeccion(
              titulo: 'Coste de la reserva',
              child: Column(
                children: [
                  _FilaReserva(
                    etiqueta: 'Alquiler (${reserva.horasTotales} h)',
                    valor: formatearPrecio(
                      reserva.importeAlquilerCentimos,
                      reserva.moneda,
                    ),
                  ),
                  _FilaReserva(
                    etiqueta: 'Extras',
                    valor: formatearPrecio(
                      reserva.totalServiciosCentimos,
                      reserva.moneda,
                    ),
                  ),
                  const Divider(),
                  _FilaReserva(
                    etiqueta: 'Total',
                    valor: formatearPrecio(
                      reserva.precioTotalCentimos,
                      reserva.moneda,
                    ),
                    destacado: true,
                  ),
                ],
              ),
            ),

            TarjetaSeccion(
              titulo: 'Persona de contacto',
              child: DatosContacto(contacto: reserva.espacio.contacto),
            ),

            const SizedBox(height: 10),
            if (reserva.estado == EstadoReserva.pendiente) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onConfirmar,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Confirmar reserva'),
                ),
              ),
              const SizedBox(height: 8),
            ],
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onVerReserva,
                  icon: const Icon(Icons.receipt_long_outlined),
                  label: const Text('Ver reserva'),
                ),
                OutlinedButton.icon(
                  onPressed: onVerDetalle,
                  icon: const Icon(Icons.visibility_outlined),
                  label: const Text('Ver espacio y lugar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Fila auxiliar para presentar una etiqueta y su valor.
class _FilaReserva extends StatelessWidget {
  const _FilaReserva({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      color: destacado ? null : Colors.black54,
      fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(etiqueta, style: estilo)),
          Expanded(
            child: Text(
              valor,
              style: destacado
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
