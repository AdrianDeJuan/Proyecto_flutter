import 'package:flutter/material.dart';

import '../../../models/resumen_tarjeta_espacio.dart';
import '../../../../../domain/models/espacio.dart';
import 'espacio_tarjeta.dart';

/// Cuadrícula adaptable que muestra las tarjetas del catálogo.
///
/// La pantalla decide qué ocurre al seleccionar un espacio; esta lista solo
/// muestra los datos recibidos y comunica la selección mediante un callback.
class ListaEspacios extends StatelessWidget {
  const ListaEspacios({
    super.key,
    required this.espacios,
    required this.obtenerResumen,
    required this.onSeleccionarEspacio,
  });

  final List<Espacio> espacios;
  final ResumenTarjetaEspacio Function(Espacio espacio) obtenerResumen;
  final ValueChanged<Espacio> onSeleccionarEspacio;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnas = constraints.maxWidth < 560
            ? 1
            : constraints.maxWidth < 900
            ? 2
            : 3;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
          itemCount: espacios.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnas,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: 450,
          ),
          itemBuilder: (context, index) {
            final espacio = espacios[index];

            return TarjetaEspacio(
              espacio: espacio,
              resumen: obtenerResumen(espacio),
              onTap: () => onSeleccionarEspacio(espacio),
            );
          },
        );
      },
    );
  }
}
