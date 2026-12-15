import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/textos/datos_contacto.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/fondo_con_imagen.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/pantalla_error.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/core/ui/estructura/snack_bar.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/widgets/detalle/carrusel_imagenes.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/widgets/detalle/lista_lugares.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/espacios/ui/widgets/detalle/seccion_opiniones.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';

import '../../../domain/models/espacio.dart';
import '../../../domain/models/lugar.dart';

import '../../core/ui/textos/fila_informacion.dart';
import '../../core/ui/estructura/tarjeta_seccion.dart';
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

  // Lugares cuya disponibilidad está desplegada.
  final Set<String> _lugaresExpandidosIds = {};

  @override
  void initState() {
    super.initState();

    _viewModel = widget.viewModel;

    // Si se llega desde Mis reservas, abrimos automáticamente ese lugar.
    final lugarInicialId = _viewModel.lugarSeleccionadoId;
    if (lugarInicialId != null) {
      _lugaresExpandidosIds.add(lugarInicialId);
    }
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
          return PantallaError(
            titulo: 'Espacio no encontrado',
            mensaje: 'No existe el espacio solicitado.',
            textoBoton: 'Volver al catálogo',
            onPressed: () => context.go(Rutas.espacios),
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
          appBar: AppBar(title: Text(espacio.nombre)),

          body: FondoConImagen(
            imagenFondo: "assets/images/Mapa_Kalos3.png",
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                // Imágenes del espacio.
                CarruselImagenes(imagenes: imagenes),

                const SizedBox(height: 22),

                // Información general del espacio.
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xCC263B70),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        espacio.nombre,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: Color(0xFFF4B832),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              espacio.ubicacion,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                      if (!_viewModel.puedePublicarComentario) {
                        mostrarSnackBar(
                          context,
                          'Necesitas iniciar sesión para publicar una opinión.',
                        );
                        return;
                      }

                      // Continuamos con la publicación.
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

  /// Abre el formulario del lugar seleccionado.
  /// Si no hay sesión, GoRouter redirige al acceso y conserva esta ruta.
  void _abrirReserva(Lugar lugar) {
    final espacio = _viewModel.espacio;
    if (espacio == null) return;

    context.push(Rutas.formularioReserva(espacio.id, lugarId: lugar.id));
  }
}
