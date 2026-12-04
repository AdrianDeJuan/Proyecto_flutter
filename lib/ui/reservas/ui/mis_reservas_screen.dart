import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estado_vacio.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/reservas/ui/mis_reservas_screen_widgets/tarjeta_reserva.dart';

import '../../../app_dependencies.dart';
import '../../../ui/perfil/ui/perfil_screen.dart';
import '../../../ui/espacios/ui/espacio_detalle_screen.dart';
import '../../../ui/espacios/view_models/detalle_espacio_view_model.dart';

import '../../../domain/models/reserva.dart';
import '../../../ui/core/ui/etiqueta_estado_reserva.dart';
import '../../../ui/core/ui/tarjeta_seccion.dart';
import '../../../utils/formato_utils.dart';
import '../view_models/mis_reservas_view_model.dart';

/// Muestra las reservas del usuario de demostración.
class MisReservasScreen extends StatelessWidget {
  const MisReservasScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final MisReservasViewModel viewModel;
  final AppDependencies dependencias;

  @override
  Widget build(BuildContext context) {
    final reservas = viewModel.reservas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis reservas'),
        actions: [
          IconButton(
            tooltip: 'Perfil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PerfilScreen(
                    viewModel: dependencias.perfilViewModel,
                    dependencias: dependencias,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      body: FondoConImagen(
        imagenFondo: "assets/images/Mapa_Kalos3.png",
        child: reservas.isEmpty
            ? const EstadoVacio(
                icono: Icons.event_busy_outlined,
                mensaje: 'Todavía no tienes reservas.',
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: reservas.length,
                itemBuilder: (context, index) {
                  final reserva = reservas[index];

                  return TarjetaReserva(
                    reserva: reserva,
                    onVerDetalle: () {
                      // Creamos el ViewModel del detalle.
                      final detalleViewModel = DetalleEspacioViewModel(
                        espacioId: reserva.espacio.id,
                        espaciosRepository: dependencias.espaciosRepository,
                        comentariosRepository:
                            dependencias.comentariosRepository,
                        disponibilidadRepository:
                            dependencias.disponibilidadRepository,
                        usuarioActual: dependencias.usuariosRepository
                            .obtenerUsuarioDemo(),
                      );

                      // Seleccionamos el mismo lugar que se reservó.
                      detalleViewModel.seleccionarLugar(reserva.lugar.id);

                      // Abrimos la pantalla de detalle.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetalleEspacioScreen(
                            viewModel: detalleViewModel,
                            dependencias: dependencias,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
