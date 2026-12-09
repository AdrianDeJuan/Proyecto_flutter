import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/disponibilidad_dia.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/franja_disponibilidad.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Panel que muestra la disponibilidad de los diferentes días.
class PanelDisponibilidad extends StatelessWidget {
  const PanelDisponibilidad({super.key, required this.dias});

  // Días y franjas horarias disponibles.
  final List<DisponibilidadDia> dias;

  @override
  Widget build(BuildContext context) {
    if (dias.isEmpty) {
      return const Text(
        'No hay información de disponibilidad para estos días.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Adaptamos el número de columnas al ancho disponible.
        final columnas = constraints.maxWidth < 500
            ? 2
            : constraints.maxWidth < 900
            ? 3
            : 4;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: dias.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            mainAxisExtent: 190,
          ),
          itemBuilder: (context, index) {
            final dia = dias[index];

            return Card(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatearDiaFecha(dia.fecha),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 10),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 8,
                          children: dia.franjas.map((franja) {
                            return _TarjetaFranja(franja: franja);
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Representa visualmente una franja libre u ocupada.
class _TarjetaFranja extends StatelessWidget {
  const _TarjetaFranja({required this.franja});

  final FranjaDisponibilidad franja;

  @override
  Widget build(BuildContext context) {
    final color = franja.disponible
        ? Colors.green.shade700
        : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Column(
        children: [
          Text(
            '${formatearHora(franja.inicio)}–'
            '${formatearHora(franja.fin)}',
            style: const TextStyle(fontSize: 12),
          ),
          Text(
            franja.disponible ? 'Libre' : 'Ocupada',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
