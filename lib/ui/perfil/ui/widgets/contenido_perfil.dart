import 'package:flutter/material.dart';

import '../../../../domain/models/usuario.dart';
import '../../../../utils/formato_utils.dart';
import '../../../core/ui/estructura/tarjeta_seccion.dart';

/// Contenido del perfil de un usuario con sesión iniciada.
class ContenidoPerfil extends StatelessWidget {
  const ContenidoPerfil({
    super.key,
    required this.usuario,
    required this.onIrAlCatalogo,
    required this.onVerReservas,
    required this.onCerrarSesion,
  });

  final Usuario usuario;
  final VoidCallback onIrAlCatalogo;
  final VoidCallback onVerReservas;
  final VoidCallback onCerrarSesion;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Datos básicos del usuario.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  child: Text(
                    obtenerIniciales(usuario.nombre),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  usuario.nombre,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  usuario.correo,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),

        // Accesos a otras secciones.
        TarjetaSeccion(
          titulo: 'Mi actividad',
          icono: Icons.person_outline,
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.meeting_room_outlined),
                  title: const Text('Espacios disponibles'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onIrAlCatalogo,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: const Text('Mis reservas'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: onVerReservas,
                ),
              ],
            ),
          ),
        ),

        // Preferencias visuales de ejemplo.
        const TarjetaSeccion(
          titulo: 'Preferencias',
          icono: Icons.tune,
          child: Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.notifications_outlined),
                  title: Text('Notificaciones'),
                  trailing: Text('Activadas'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.language),
                  title: Text('Idioma'),
                  trailing: Text('Español'),
                ),
              ],
            ),
          ),
        ),

        // Información de la aplicación.
        const TarjetaSeccion(
          titulo: 'Acerca de la aplicación',
          icono: Icons.info_outline,
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reserva de espacios',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Versión 1.0.0',
                    style: TextStyle(color: Colors.black54),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Aplicación para consultar espacios, conocer sus '
                    'características y gestionar reservas de demostración.',
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Acción de cierre de sesión.
        OutlinedButton.icon(
          onPressed: onCerrarSesion,
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFB42318),
            backgroundColor: const Color(0xFFFFF0EE),
            side: const BorderSide(color: Color(0xFFD97770)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
