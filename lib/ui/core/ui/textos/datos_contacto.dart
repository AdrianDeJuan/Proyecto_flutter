import 'package:flutter/material.dart';

import 'package:flutter_proyecto_reservar_espacios/domain/models/contacto_local.dart';

import 'fila_informacion.dart';

/// Presenta los datos de contacto de un espacio.
class DatosContacto extends StatelessWidget {
  const DatosContacto({super.key, required this.contacto});

  final ContactoLocal contacto;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FilaInformacion(
          icono: Icons.person_outline,
          etiqueta: 'Nombre',
          valor: contacto.nombre,
        ),
        FilaInformacion(
          icono: Icons.phone_outlined,
          etiqueta: 'Teléfono',
          valor: contacto.telefono,
        ),
        FilaInformacion(
          icono: Icons.email_outlined,
          etiqueta: 'Correo',
          valor: contacto.correo,
        ),
      ],
    );
  }
}
