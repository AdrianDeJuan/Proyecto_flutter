import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_proyecto_reservar_espacios/routing/rutas.dart';

import '../../../app_dependencies.dart';
import '../../core/ui/estructura/dialogo_confirmacion.dart';
import '../../core/ui/estructura/fondo_con_imagen.dart';
import '../view_models/perfil_view_model.dart';
import 'widgets/contenido_perfil.dart';
import 'widgets/perfil_sin_sesion.dart';

/// Pantalla del perfil del usuario actual.
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({
    super.key,
    required this.viewModel,
    required this.dependencias,
  });

  final PerfilViewModel viewModel;
  final AppDependencies dependencias;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final usuario = viewModel.usuario;

        return Scaffold(
          appBar: AppBar(title: const Text('Mi perfil')),
          body: FondoConImagen(
            imagenFondo: 'assets/images/Mapa_Kalos3.png',
            child: usuario == null
                ? PerfilSinSesion(
                    onIniciarSesion: () {
                      context.go(Rutas.acceso);
                    },
                  )
                : ContenidoPerfil(
                    usuario: usuario,
                    onIrAlCatalogo: () {
                      context.go(Rutas.espacios);
                    },
                    onVerReservas: () {
                      context.go(Rutas.reservas);
                    },
                    onCerrarSesion: () {
                      _cerrarSesion(context);
                    },
                  ),
          ),
        );
      },
    );
  }

  /// Cierra la sesión solo después de confirmar la acción.
  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Cerrar sesión',
      mensaje: 'Se cerrará tu sesión y se eliminarán los datos privados de navegación.',
      textoConfirmar: 'Cerrar sesión',
    );
    if (!confirmado || !context.mounted) return;

    dependencias.limpiarBorradorReserva();
    viewModel.cerrarSesion();

    // go reemplaza la ruta privada y evita volver a ella con Atrás.
    context.go(Rutas.acceso);
  }
}