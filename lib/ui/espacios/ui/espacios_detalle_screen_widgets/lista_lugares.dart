import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/lugar.dart';
import 'package:flutter_proyecto_reservar_espacios/domain/models/disponibilidad_dia.dart';

import 'tarjeta_lugar_detalle.dart';
import 'panel_disponibilidad.dart';

/// Construye la lista de lugares reservables de un espacio.
class ListaLugares extends StatelessWidget {
  const ListaLugares({
    super.key,
    required this.lugares,
    required this.lugaresExpandidosIds,
    required this.disponibilidadesPorLugar,
    required this.onAlternarDisponibilidad,
    required this.onReservar,
  });

  // Lugares que contiene el espacio.
  final List<Lugar> lugares;

  // Identificadores de los lugares que están desplegados.
  final Set<String> lugaresExpandidosIds;

  // Disponibilidad correspondiente a cada lugar desplegado.
  final Map<String, List<DisponibilidadDia>> disponibilidadesPorLugar;

  // Acciones que debe ejecutar la pantalla.
  final ValueChanged<Lugar> onAlternarDisponibilidad;
  final ValueChanged<Lugar> onReservar;

  @override
  Widget build(BuildContext context) {
    if (lugares.isEmpty) {
      return const Text('Este espacio todavía no tiene lugares reservables.');
    }

    return Column(
      children: lugares.map((lugar) {
        final expandido = lugaresExpandidosIds.contains(lugar.id);

        return TarjetaLugarDetalle(
          lugar: lugar,
          expandido: expandido,

          // Cada lugar recibe exclusivamente su disponibilidad.
          contenidoDisponibilidad: expandido
              ? PanelDisponibilidad(
                  dias: disponibilidadesPorLugar[lugar.id] ?? const [],
                )
              : null,

          onAlternarDisponibilidad: () {
            onAlternarDisponibilidad(lugar);
          },

          onReservar: () {
            onReservar(lugar);
          },
        );
      }).toList(),
    );
  }
}
