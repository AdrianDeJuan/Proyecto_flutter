import 'package:flutter/material.dart';

/// Filtros visuales del catálogo de espacios.
///
/// Recibe los valores y las acciones desde EspaciosScreen.
class FiltrosEspacios extends StatelessWidget {
  const FiltrosEspacios({
    super.key,
    required this.busquedaController,
    required this.ubicaciones,
    required this.actividades,
    required this.ubicacionSeleccionada,
    required this.actividadSeleccionada,
    required this.soloDestacados,
    required this.hayFiltrosActivos,
    required this.onBusquedaChanged,
    required this.onUbicacionChanged,
    required this.onActividadChanged,
    required this.onSoloDestacadosChanged,
    required this.onLimpiarFiltros,
  });

  final TextEditingController busquedaController;
  final List<String> ubicaciones;
  final List<String> actividades;
  final String? ubicacionSeleccionada;
  final String? actividadSeleccionada;
  final bool soloDestacados;
  final bool hayFiltrosActivos;

  final ValueChanged<String> onBusquedaChanged;
  final ValueChanged<String?> onUbicacionChanged;
  final ValueChanged<String?> onActividadChanged;
  final ValueChanged<bool> onSoloDestacadosChanged;
  final VoidCallback onLimpiarFiltros;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: busquedaController,
              onChanged: onBusquedaChanged,
              decoration: const InputDecoration(
                hintText: 'Buscar por espacio, lugar o actividad',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final ancho = constraints.maxWidth < 560
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 12) / 2;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: ancho,
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(
                          'ubicacion:${ubicacionSeleccionada ?? 'Todas'}',
                        ),
                        initialValue: ubicacionSeleccionada ?? 'Todas',
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Ubicación',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'Todas',
                            child: Text('Todas las ubicaciones'),
                          ),
                          ...ubicaciones.map(
                            (ubicacion) => DropdownMenuItem(
                              value: ubicacion,
                              child: Text(
                                ubicacion,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: onUbicacionChanged,
                      ),
                    ),
                    SizedBox(
                      width: ancho,
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(
                          'actividad:${actividadSeleccionada ?? 'Todas'}',
                        ),
                        initialValue: actividadSeleccionada ?? 'Todas',
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Actividad',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'Todas',
                            child: Text('Todas las actividades'),
                          ),
                          ...actividades.map(
                            (actividad) => DropdownMenuItem(
                              value: actividad,
                              child: Text(
                                actividad,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: onActividadChanged,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  selected: soloDestacados,
                  avatar: const Icon(Icons.star_outline, size: 18),
                  label: const Text('Solo destacados'),
                  onSelected: onSoloDestacadosChanged,
                ),
                TextButton.icon(
                  onPressed: hayFiltrosActivos ? onLimpiarFiltros : null,
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  label: const Text('Limpiar filtros'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
