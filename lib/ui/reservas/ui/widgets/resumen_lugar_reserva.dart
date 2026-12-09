import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/espacio.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';
import 'package:flutter_proyecto_reservar_espacios/utils/formato_utils.dart';

/// Resumen visual del lugar que se va a reservar.
class ResumenLugarReserva extends StatelessWidget {
  const ResumenLugarReserva({
    super.key,
    required this.espacio,
    required this.lugar,
  });

  // Recinto al que pertenece el lugar.
  final Espacio espacio;

  // Lugar concreto que se va a reservar.
  final Lugar lugar;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          // Imagen representativa del espacio.
          SizedBox(
            width: 112,
            height: 130,
            child: Image.asset(
              espacio.imagenAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(
                  color: Color(0xFFE7EEF1),
                  child: Icon(Icons.meeting_room_outlined, size: 38),
                );
              },
            ),
          ),

          // Información del lugar reservado.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lugar.nombre,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    espacio.nombre,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 5),
                  Text(espacio.ubicacion),
                  const SizedBox(height: 5),
                  Text(
                    '${lugar.aforo} personas · '
                    '${formatearPrecio(lugar.precioHoraCentimos, lugar.moneda)}/h',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
