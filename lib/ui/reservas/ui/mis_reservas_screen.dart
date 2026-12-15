import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/estado_vacio.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/widgets/tarjeta_reserva.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../view_models/mis_reservas_view_model.dart';

/// Muestra únicamente las reservas del usuario de la sesión actual.
class MisReservasScreen extends StatelessWidget {
  const MisReservasScreen({super.key, required this.viewModel});

  final MisReservasViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis reservas')),
      body: FondoConImagen(
        imagenFondo: "assets/images/Mapa_Kalos3.png",
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            final reservas = viewModel.reservas;

            if (!viewModel.haySesion) {
              return const EstadoVacio(
                icono: Icons.lock_outline,
                mensaje:
                    'Tienes que iniciar sesión para consultar tus reservas.',
              );
            }

            if (reservas.isEmpty) {
              return const EstadoVacio(
                icono: Icons.event_busy_outlined,
                mensaje: 'Todavía no tienes reservas.',
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reservas.length,
              itemBuilder: (context, index) {
                final reserva = reservas[index];

                return TarjetaReserva(
                  reserva: reserva,
                  onVerReserva: () {
                    context.push(Rutas.reserva(reserva.id));
                  },
                  onConfirmar: () {
                    final confirmada = viewModel.confirmarReserva(reserva.id);

                    if (confirmada) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reserva confirmada correctamente.'),
                        ),
                      );
                    }
                  },
                  onVerDetalle: () {
                    context.push(
                      Rutas.espacioConLugar(
                        reserva.espacio.id,
                        reserva.lugar.id,
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
