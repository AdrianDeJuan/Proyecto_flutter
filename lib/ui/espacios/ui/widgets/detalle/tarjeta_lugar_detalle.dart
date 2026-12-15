import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Tarjeta que presenta un lugar reservable y sus características.
class TarjetaLugarDetalle extends StatelessWidget {
  const TarjetaLugarDetalle({
    super.key,
    required this.lugar,
    required this.expandido,
    required this.onAlternarDisponibilidad,
    required this.onReservar,
    this.contenidoDisponibilidad,
  });

  // Lugar que se presenta.
  final Lugar lugar;

  // Indica si se está mostrando su disponibilidad.
  final bool expandido;

  // Contenido de disponibilidad preparado por la pantalla.
  final Widget? contenidoDisponibilidad;

  // Acciones que coordina la pantalla.
  final VoidCallback onAlternarDisponibilidad;
  final VoidCallback onReservar;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nombre del lugar.
            Text(lugar.nombre, style: Theme.of(context).textTheme.titleLarge),

            const SizedBox(height: 8),

            Text(lugar.descripcion),

            const SizedBox(height: 12),

            // Aforo y precio.
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _DatoResumen(
                  icono: Icons.people_outline,
                  etiqueta: 'Aforo',
                  valor: '${lugar.aforo} personas',
                ),
                _DatoResumen(
                  icono: Icons.payments_outlined,
                  etiqueta: 'Precio por hora',
                  valor: formatearPrecio(
                    lugar.precioHoraCentimos,
                    lugar.moneda,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Actividades admitidas.
            const Text(
              'Actividades admitidas',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            if (lugar.actividades.isEmpty)
              const Text('Sin actividades especificadas.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: lugar.actividades.map((actividad) {
                  return Chip(label: Text(actividad));
                }).toList(),
              ),

            const SizedBox(height: 14),

            // Equipamiento disponible.
            const Text(
              'Equipamiento',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            if (lugar.equipamiento.isEmpty)
              const Text('Sin equipamiento especificado.')
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: lugar.equipamiento.map((elemento) {
                  return Chip(
                    avatar: const Icon(Icons.check_circle_outline, size: 18),
                    label: Text(elemento),
                  );
                }).toList(),
              ),

            const SizedBox(height: 14),

            // Servicios adicionales.
            const Text(
              'Servicios adicionales',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            if (lugar.serviciosDisponibles.isEmpty)
              const Text('Sin servicios adicionales.')
            else
              Column(
                children: lugar.serviciosDisponibles.map((servicio) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.add_circle_outline),
                    title: Text(servicio.nombre),
                    subtitle: Text(servicio.descripcion),
                    trailing: Text(
                      formatearPrecio(servicio.precioCentimos, lugar.moneda),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              ),

            const SizedBox(height: 12),

            // Botón para consultar u ocultar la disponibilidad.
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAlternarDisponibilidad,
                icon: Icon(
                  expandido ? Icons.expand_less : Icons.calendar_month_outlined,
                ),
                label: Text(
                  expandido
                      ? 'Ocultar disponibilidad'
                      : 'Consultar disponibilidad',
                ),
              ),
            ),

            // Disponibilidad del lugar seleccionado.
            if (expandido) ...[
              const Divider(height: 28),

              Text(
                'Disponibilidad de ${lugar.nombre}',
                style: Theme.of(context).textTheme.titleMedium,
              ),

              const SizedBox(height: 12),

              if (contenidoDisponibilidad != null) contenidoDisponibilidad!,

              const SizedBox(height: 16),
            ],

            const SizedBox(height: 12),

            // Botón para iniciar la reserva.
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onReservar,
                icon: const Icon(Icons.calendar_month),
                label: const Text('Reservar este lugar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pequeña tarjeta que presenta un dato resumido.
class _DatoResumen extends StatelessWidget {
  const _DatoResumen({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(etiqueta, style: Theme.of(context).textTheme.labelSmall),
              Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
