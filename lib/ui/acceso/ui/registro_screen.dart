import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/acceso/ui/widgets/encabezado_acceso.dart';

import 'widgets/contenedor_con_fondo.dart';

/// Formulario visual de registro.
/// La entrega utiliza datos simulados, por lo que no crea usuarios persistentes.
class RegistroScreen extends StatelessWidget {
  const RegistroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ContenedorAcceso(
        maxWidth: 460,
        paddingExterior: const EdgeInsets.all(20),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            // Cabecera con las imágenes decorativas.
            const EncabezadoAcceso(titulo: "Registrate"),

            const SizedBox(height: 20),

            // Campo de nombre completo.
            const TextField(
              decoration: InputDecoration(
                labelText: 'Nombre completo',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),

            const SizedBox(height: 14),

            // Campo de correo electrónico.
            const TextField(
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'Correo electrónico',
                prefixIcon: Icon(Icons.email_outlined),
              ),
            ),

            const SizedBox(height: 14),

            // Campo de contraseña.
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),

            const SizedBox(height: 14),

            // Campo para repetir la contraseña.
            const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Repetir contraseña',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),

            const SizedBox(height: 22),

            // Botón de registro simulado.
            FilledButton(
              onPressed: () {
                // Volvemos al Login que quedó debajo.
                Navigator.pop(context);
              },
              child: const Text('Crear cuenta'),
            ),

            const SizedBox(height: 24),

            // Volvemos al Login.
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Ya tengo una cuenta'),
            ),
          ],
        ),
      ),
    );
  }
}
