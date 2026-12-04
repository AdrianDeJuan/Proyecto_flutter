import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estado_vacio.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/fondo_con_imagen.dart';

import '../../../app_dependencies.dart';
import '../../../domain/models/espacio.dart';
import '../../../ui/perfil/ui/perfil_screen.dart';
import '../../../ui/reservas/ui/mis_reservas_screen.dart';
import '../../../ui/core/ui/espacio_tarjeta.dart';

import '../view_models/detalle_espacio_view_model.dart';
import '../view_models/espacios_view_model.dart';
import 'espacio_detalle_screen.dart';

/// Catálogo de espacios disponibles.
class EspaciosScreen extends StatelessWidget {
  const EspaciosScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final EspaciosViewModel viewModel;
  final AppDependencies dependencias;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/pokeball.png', width: 35, height: 35),
            const SizedBox(width: 10),
            const Text('Explorar Kalos'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mis reservas',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MisReservasScreen(
                    viewModel: dependencias.misReservasViewModel,
                    dependencias: dependencias,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.calendar_month_outlined),
          ),
          IconButton(
            tooltip: 'Mi perfil',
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
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, child) {
          final espacios = viewModel.espaciosFiltrados;

          return FondoConImagen(
            imagenFondo: 'assets/images/Mapa_Kalos3.png',
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    onChanged: viewModel.cambiarBusqueda,
                    decoration: const InputDecoration(
                      hintText: 'Buscar por nombre, ubicación o actividad',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),

                // Catálogo o mensaje cuando no hay resultados.
                Expanded(
                  child: espacios.isEmpty
                      ? const EstadoVacio(
                          icono: Icons.search_off,
                          mensaje: 'No se han encontrado espacios.',
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // Adaptamos las columnas al ancho disponible.
                            final columnas = constraints.maxWidth < 560
                                ? 1
                                : constraints.maxWidth < 900
                                ? 2
                                : 3;

                            return GridView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: espacios.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columnas,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    mainAxisExtent: 380,
                                  ),
                              itemBuilder: (context, index) {
                                final Espacio espacio = espacios[index];

                                return TarjetaEspacio(
                                  espacio: espacio,
                                  onTap: () {
                                    // Preparamos el ViewModel del detalle.
                                    final detalleViewModel =
                                        DetalleEspacioViewModel(
                                          espacioId: espacio.id,
                                          espaciosRepository:
                                              dependencias.espaciosRepository,
                                          comentariosRepository: dependencias
                                              .comentariosRepository,
                                          disponibilidadRepository: dependencias
                                              .disponibilidadRepository,
                                          usuarioActual: dependencias
                                              .usuariosRepository
                                              .obtenerUsuarioDemo(),
                                        );

                                    // Navegamos al detalle.
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            DetalleEspacioScreen(
                                              viewModel: detalleViewModel,
                                              dependencias: dependencias,
                                            ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
