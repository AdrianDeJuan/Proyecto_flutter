import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/datos_contacto.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/espacios_detalle_screen_widgets/carrusel_imagenes.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/espacios_detalle_screen_widgets/lista_lugares.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/espacios_detalle_screen_widgets/seccion_opiniones.dart';

import '../../../app_dependencies.dart';
import '../../../ui/reservas/ui/mis_reservas_screen.dart';
import '../../../ui/reservas/ui/nueva_reserva_screen.dart';
import '../../../ui/reservas/view_models/nueva_reserva_view_model.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';

import '../../../ui/core/ui/fila_informacion.dart';
import '../../../ui/core/ui/tarjeta_seccion.dart';
import '../view_models/detalle_espacio_view_model.dart';

/// Pantalla que presenta toda la información de un espacio.
class DetalleEspacioScreen extends StatefulWidget {
  const DetalleEspacioScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final DetalleEspacioViewModel viewModel;
  final AppDependencies dependencias;

  @override
  State<DetalleEspacioScreen> createState() => _DetalleEspacioScreenState();
}

class _DetalleEspacioScreenState extends State<DetalleEspacioScreen> {
  late final DetalleEspacioViewModel _viewModel;

  // Identificador del lugar cuya disponibilidad está desplegada.
  // Identificadores de los lugares cuya disponibilidad está desplegada.
  final Set<String> _lugaresExpandidosIds = {};

  @override
  void initState() {
    super.initState();

    _viewModel = widget.viewModel;
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, child) {
        final Espacio? espacio = _viewModel.espacio;

        if (espacio == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Espacio no encontrado')),
            body: const Center(child: Text('No existe el espacio solicitado.')),
          );
        }

        // Obtenemos la disponibilidad de cada lugar que está desplegado.
        final disponibilidadesPorLugar = {
          for (final lugar in espacio.lugares)
            if (_lugaresExpandidosIds.contains(lugar.id))
              lugar.id: _viewModel.obtenerDisponibilidad(lugar.id),
        };

        final imagenes = espacio.imagenesAssets.isNotEmpty
            ? espacio.imagenesAssets
            : [espacio.imagenAsset];

        return Scaffold(
          appBar: AppBar(
            title: Text(espacio.nombre),
            actions: [
              IconButton(
                tooltip: 'Mis reservas',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => MisReservasScreen(
                        viewModel: widget.dependencias.misReservasViewModel,
                        dependencias: widget.dependencias,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.calendar_month_outlined),
              ),
            ],
          ),

          body: FondoConImagen(
            imagenFondo: "assets/images/Mapa_Kalos3.png",
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // Imágenes del espacio.
                CarruselImagenes(imagenes: imagenes),

                const SizedBox(height: 22),

                // Información general del espacio.
                Text(
                  espacio.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),

                const SizedBox(height: 8),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(espacio.ubicacion)),
                  ],
                ),

                const SizedBox(height: 16),

                if (espacio.destacado)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Chip(
                      avatar: Icon(Icons.star, color: Colors.amber, size: 18),
                      label: Text('Espacio destacado'),
                    ),
                  ),

                // Descripción.
                TarjetaSeccion(
                  titulo: 'Descripción',
                  icono: Icons.description_outlined,
                  child: Text(espacio.descripcion),
                ),

                // Lugares reservables y sus disponibilidades.
                TarjetaSeccion(
                  titulo: 'Lugares reservables',
                  icono: Icons.meeting_room_outlined,
                  child: ListaLugares(
                    lugares: espacio.lugares,
                    lugaresExpandidosIds: _lugaresExpandidosIds,
                    disponibilidadesPorLugar: disponibilidadesPorLugar,
                    onAlternarDisponibilidad: _alternarDisponibilidad,
                    onReservar: _abrirReserva,
                  ),
                ),

                // Contacto general del espacio.
                TarjetaSeccion(
                  titulo: 'Contacto local',
                  icono: Icons.contact_phone_outlined,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: DatosContacto(contacto: espacio.contacto),
                    ),
                  ),
                ),

                // Horario y condiciones generales.
                TarjetaSeccion(
                  titulo: 'Información de uso',
                  icono: Icons.info_outline,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FilaInformacion(
                            icono: Icons.schedule,
                            etiqueta: 'Horario',
                            valor: espacio.horario,
                          ),
                          FilaInformacion(
                            icono: Icons.rule_outlined,
                            etiqueta: 'Condiciones',
                            valor: espacio.condicionesUso,
                          ),
                          FilaInformacion(
                            icono: Icons.language,
                            etiqueta: 'Sitio web',
                            valor: espacio.sitioWeb ?? 'Sin sitio web',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Opiniones del espacio completo.
                TarjetaSeccion(
                  titulo: 'Opiniones',
                  icono: Icons.star_outline,
                  child: SeccionOpiniones(
                    comentarios: _viewModel.comentarios,
                    puntuacionMedia: _viewModel.puntuacionMedia,
                    numeroOpiniones: _viewModel.numeroOpiniones,
                    onPublicar: (texto, puntuacion) {
                      _viewModel.agregarComentario(
                        texto: texto,
                        puntuacion: puntuacion,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Despliega un lugar y actualiza la disponibilidad consultada.
  /// Despliega u oculta la disponibilidad de un lugar.
  void _alternarDisponibilidad(Lugar lugar) {
    setState(() {
      if (_lugaresExpandidosIds.contains(lugar.id)) {
        _lugaresExpandidosIds.remove(lugar.id);
      } else {
        _lugaresExpandidosIds.add(lugar.id);
      }
    });
  }

  /// Abre el formulario de reserva del lugar seleccionado.
  void _abrirReserva(Lugar lugar) {
    final viewModel = NuevaReservaViewModel(
      lugarId: lugar.id,
      espaciosRepository: widget.dependencias.espaciosRepository,
      usuariosRepository: widget.dependencias.usuariosRepository,
      reservasRepository: widget.dependencias.reservasRepository,
      disponibilidadRepository: widget.dependencias.disponibilidadRepository,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => NuevaReservaScreen(
          viewModel: viewModel,
          dependencias: widget.dependencias,
        ),
      ),
    );
  }
}
