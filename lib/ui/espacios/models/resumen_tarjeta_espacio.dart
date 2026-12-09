/// Datos derivados que necesita la tarjeta del catálogo.
///
/// No es un modelo de dominio: agrupa la información que EspaciosViewModel
/// prepara para que TarjetaEspacio únicamente tenga que representarla.
class ResumenTarjetaEspacio {
  const ResumenTarjetaEspacio({
    required this.actividades,
    required this.precioMinimoCentimos,
    required this.precioMaximoCentimos,
    required this.moneda,
    required this.aforoMinimo,
    required this.aforoMaximo,
  });

  final List<String> actividades;
  final int? precioMinimoCentimos;
  final int? precioMaximoCentimos;
  final String? moneda;
  final int? aforoMinimo;
  final int? aforoMaximo;
}
