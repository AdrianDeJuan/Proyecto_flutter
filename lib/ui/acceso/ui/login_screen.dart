import 'package:flutter/material.dart';
import 'package:flutter_proyecto_reservar_espacios/ui/acceso/ui/widgets/encabezado_acceso.dart';

import '../../../app_dependencies.dart';
import '../../espacios/ui/espacios_screen.dart';
import 'registro_screen.dart';
import 'widgets/contenedor_con_fondo.dart';

/// Pantalla de acceso de demostración.
/// No autentica contra un servidor: permite entrar al catálogo.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.dependencias});

  // Recibimos las dependencias creadas al iniciar la aplicación.
  final AppDependencies dependencias;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ContenedorAcceso(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),

            const EncabezadoAcceso(titulo: "Inicia sesion"),

            const SizedBox(height: 8),

            const Text(
              'Encuentra el espacio adecuado para tu actividad.',
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 28),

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

            const SizedBox(height: 22),

            // Botón de acceso simulado.
            FilledButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EspaciosScreen(
                      viewModel: dependencias.espaciosViewModel,
                      dependencias: dependencias,
                    ),
                  ),
                  (route) => false,
                );
              },
              child: const Text('Entrar'),
            ),

            const SizedBox(height: 16),

            // Botones de acceso social simulado.
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EspaciosScreen(
                            viewModel: dependencias.espaciosViewModel,
                            dependencias: dependencias,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.g_mobiledata, size: 26),
                    label: const Text('Google'),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EspaciosScreen(
                            viewModel: dependencias.espaciosViewModel,
                            dependencias: dependencias,
                          ),
                        ),
                        (route) => false,
                      );
                    },
                    icon: const Icon(Icons.phone_iphone_outlined),
                    label: const Text('Apple'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Acceso al formulario de registro.
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegistroScreen(),
                  ),
                );
              },
              child: const Text('¿No tienes cuenta? Regístrate'),
            ),

            const SizedBox(height: 4),

            // Acceso a la aplicación sin iniciar sesión.
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EspaciosScreen(
                      viewModel: dependencias.espaciosViewModel,
                      dependencias: dependencias,
                    ),
                  ),
                  (route) => false,
                );
              },
              child: const Text('Continuar sin iniciar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
