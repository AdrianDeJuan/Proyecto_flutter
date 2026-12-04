import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/app_theme.dart';

import '../../../domain/models/espacio.dart';
import '../../../utils/formato_utils.dart';

/// Tarjeta reutilizable para representar un espacio en el catálogo o en listas.
class TarjetaEspacio extends StatelessWidget {
  const TarjetaEspacio({super.key, required this.espacio, required this.onTap});

  final Espacio espacio;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Recopilamos las actividades de todos los lugares sin repetirlas.
    final actividades = espacio.lugares
        .expand((lugar) => lugar.actividades)
        .toSet()
        .toList();

    // Calculamos el precio mínimo entre los lugares del espacio.
    final monedas = espacio.lugares.map((lugar) => lugar.moneda).toSet();

    final precios = espacio.lugares
        .map((lugar) => lugar.precioHoraCentimos)
        .toList();

    final precioMinimo = precios.isEmpty
        ? null
        : precios.reduce((a, b) => a < b ? a : b);

    final precioMaximo = precios.isEmpty
        ? null
        : precios.reduce((a, b) => a > b ? a : b);

    // Calculamos el aforo mínimo y máximo de los lugares.
    final aforos = espacio.lugares.map((lugar) => lugar.aforo).toList();

    final aforoMinimo = aforos.isEmpty
        ? null
        : aforos.reduce((a, b) => a < b ? a : b);

    final aforoMaximo = aforos.isEmpty
        ? null
        : aforos.reduce((a, b) => a > b ? a : b);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen principal del espacio.
            SizedBox(
              height: 165,
              width: double.infinity,
              child: Image.asset(
                espacio.imagenAsset,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const _ImagenEspacioVacia(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre y destacado.
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          espacio.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (espacio.destacado)
                        const Icon(Icons.star, color: Colors.amber, size: 19),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Ubicación.
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          espacio.ubicacion,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Actividades disponibles en sus diferentes lugares.
                  if (actividades.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        ...actividades.take(2).map((actividad) {
                          return Chip(
                            label: Text(actividad),
                            backgroundColor: AppTheme.colorFondoTextButton,
                            labelStyle: const TextStyle(
                              color: AppTheme.colorAppBar,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            side: BorderSide.none,
                            visualDensity: VisualDensity.compact,
                          );
                        }),
                        if (actividades.length > 2)
                          Chip(
                            label: Text('+${actividades.length - 2}'),
                            backgroundColor: AppTheme.colorFondoTextButton,
                            side: BorderSide.none,
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),

                  const SizedBox(height: 8),

                  // Número de lugares y precio orientativo.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${espacio.lugares.length} '
                          '${espacio.lugares.length == 1 ? 'lugar reservable' : 'lugares reservables'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (precioMinimo != null && monedas.length == 1)
                        Flexible(
                          child: Text(
                            precioMinimo == precioMaximo
                                ? '${formatearPrecio(precioMinimo, monedas.first)}/h'
                                : '${formatearPrecio(precioMinimo, monedas.first)} – '
                                      '${formatearPrecio(precioMaximo!, monedas.first)}/h',
                            textAlign: TextAlign.end,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        )
                      else
                        const Text('Consultar tarifas'),
                    ],
                  ),
                  if (aforoMinimo != null && aforoMaximo != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, size: 16),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            aforoMinimo == aforoMaximo
                                ? 'Aforo: $aforoMinimo personas'
                                : 'Aforo: $aforoMinimo–$aforoMaximo personas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder visual para cuando una imagen todavía no está disponible.
class _ImagenEspacioVacia extends StatelessWidget {
  const _ImagenEspacioVacia();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blueGrey.shade50,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 44,
        color: Colors.blueGrey.shade300,
      ),
    );
  }
}
