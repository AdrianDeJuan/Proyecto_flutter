import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/datos_contacto.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/etiqueta_estado_reserva.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/tarjeta_seccion.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Tarjeta que presenta la información de una reserva.
class TarjetaReserva extends StatelessWidget {
  const TarjetaReserva({
    super.key,
    required this.reserva,
    required this.onVerDetalle,
  });

  // Reserva cuyos datos se mostrarán.
  final Reserva reserva;

  // Acción que ejecutará la pantalla al solicitar ver el detalle.
  final VoidCallback onVerDetalle;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lugar reservado y estado.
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

            // Datos de la reserva.
            TarjetaSeccion(
              titulo: 'Detalles',
              child: Column(
                children: [
                  _FilaReserva(etiqueta: 'Actividad', valor: reserva.actividad),
                  _FilaReserva(
                    etiqueta: 'Fecha',
                    valor: formatearFecha(reserva.inicio),
                  ),
                  _FilaReserva(
                    etiqueta: 'Horario',
                    valor:
                        '${formatearHora(reserva.inicio)} – '
                        '${formatearHora(reserva.fin)}',
                  ),
                  _FilaReserva(
                    etiqueta: 'Asistentes',
                    valor: '${reserva.asistentes}',
                  ),
                  _FilaReserva(
                    etiqueta: 'Ubicación',
                    valor: reserva.espacio.ubicacion,
                  ),
                ],
              ),
            ),

            // Servicios contratados y sus importes.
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

            // Datos económicos.
            TarjetaSeccion(
              titulo: 'Coste de la reserva',
              child: Column(
                children: [
                  _FilaReserva(
                    etiqueta: 'Tarifa por hora',
                    valor: formatearPrecio(
                      reserva.tarifaHoraCentimos,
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

            // Datos de contacto.
            TarjetaSeccion(
              titulo: 'Persona de contacto',
              child: DatosContacto(contacto: reserva.espacio.contacto),
            ),

            const SizedBox(height: 10),

            // La tarjeta comunica la pulsación mediante el callback.
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: onVerDetalle,
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Ver espacio y lugar'),
              ),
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
