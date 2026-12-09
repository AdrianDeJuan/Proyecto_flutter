import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../view_models/espacios_view_model.dart';
import '../../core/ui/estructura/fondo_con_imagen.dart';
import 'widgets/catalogo/estado_sin_resultados.dart';
import 'widgets/catalogo/filtros_espacios.dart';
import 'widgets/catalogo/lista_espacios.dart';

/// Catálogo de espacios con búsqueda y filtros.
class EspaciosScreen extends StatefulWidget {
  const EspaciosScreen({super.key, required this.viewModel});

  final EspaciosViewModel viewModel;

  @override
  State<EspaciosScreen> createState() => _EspaciosScreenState();
}

class _EspaciosScreenState extends State<EspaciosScreen> {
  late final TextEditingController _busquedaController;

  @override
  void initState() {
    super.initState();
    _busquedaController = TextEditingController(
      text: widget.viewModel.busqueda,
    );
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _limpiarFiltros() {
    _busquedaController.clear();
    widget.viewModel.limpiarFiltros();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FondoConImagen(
        imagenFondo: 'assets/images/Mapa_Kalos3.png',
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, child) {
            final viewModel = widget.viewModel;
            final espacios = viewModel.espaciosFiltrados;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                  child: FiltrosEspacios(
                    busquedaController: _busquedaController,
                    ubicaciones: viewModel.ubicacionesDisponibles,
                    actividades: viewModel.actividadesDisponibles,
                    ubicacionSeleccionada: viewModel.ubicacionSeleccionada,
                    actividadSeleccionada: viewModel.actividadSeleccionada,
                    soloDestacados: viewModel.soloDestacados,
                    hayFiltrosActivos: viewModel.hayFiltrosActivos,
                    onBusquedaChanged: viewModel.cambiarBusqueda,
                    onUbicacionChanged: viewModel.cambiarUbicacion,
                    onActividadChanged: viewModel.cambiarActividad,
                    onSoloDestacadosChanged: viewModel.cambiarSoloDestacados,
                    onLimpiarFiltros: _limpiarFiltros,
                  ),
                ),
                Expanded(
                  child: espacios.isEmpty
                      ? EstadoSinResultados(
                          hayFiltros: viewModel.hayFiltrosActivos,
                          onLimpiarFiltros: _limpiarFiltros,
                        )
                      : ListaEspacios(
                          espacios: espacios,
                          obtenerResumen: viewModel.resumenDe,
                          onSeleccionarEspacio: (espacio) {
                            context.push(Rutas.espacio(espacio.id));
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
