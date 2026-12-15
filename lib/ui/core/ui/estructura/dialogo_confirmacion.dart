import 'package:flutter/material.dart';

/// Muestra un diálogo común para confirmar acciones que pueden descartar datos
/// o cerrar la sesión.
Future<bool> mostrarDialogoConfirmacion(
  //Necesitamos el context para poder construir el widget de alerta por encima de en este caso acceso
  BuildContext context, {
  //Parametros nombrados, para llamar la funcion tienes que poner el nombre del parametro en vez del orden de como esta puesta la funcion
  required String titulo,
  required String mensaje,
  required String textoConfirmar,
}) async {
  //show dialog pone una capa por encima un widget que tapara el de abajo pero no desaparecera
  final confirmado = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colores = Theme.of(context).colorScheme;
      //De base es opaco por eso se puede ver la capa de atras que aun no esta eliminada
      return AlertDialog(
        //Redondea la pantalla de alerta
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            //Vuelve a acceso (Estamos en la pantalla de confirmacion) y devuelve el booleano de la funcion que esta esperando
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colores.error,
              foregroundColor: colores.onError,
            ),
            //Vuelve a acceso (Estamos en la pantalla de confirmacion) y devuelve el booleano de la funcion que esta esperando
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(textoConfirmar),
          ),
        ],
      );
    },
  );

  return confirmado ?? false;
}
