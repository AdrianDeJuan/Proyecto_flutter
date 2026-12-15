import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Carrusel de imágenes con controles manuales y avance automático.
class CarruselImagenes extends StatefulWidget {
  const CarruselImagenes({
    super.key,
    required this.imagenes,
    this.altura = 400,
    this.autoAvance = true,
    this.intervaloAutoAvance = const Duration(seconds: 5),
  });

  // Imágenes que se mostrarán.
  final List<String> imagenes;

  // Altura del carrusel.
  final double altura;

  // Permite activar o desactivar el avance automático.
  final bool autoAvance;

  // Tiempo entre cambios automáticos.
  final Duration intervaloAutoAvance;

  @override
  State<CarruselImagenes> createState() => _CarruselImagenesState();
}

class _CarruselImagenesState extends State<CarruselImagenes> {
  // Empezamos lejos del principio para permitir volver desde la primera
  // imagen a la última sin llegar al límite del PageView.
  //Permite simular que el carrusel puede avanzar y retroceder indefinidamente.
  //Posicion virtual
  static const int _vueltasIniciales = 10000;

  //Controla el desplazamiento entre imágenes.
  late PageController _pageController;
  //Controla el avance automático.
  Timer? _temporizador;
  //Recuerda la página en la que estamos.
  int _paginaVirtualActual = 0;

  bool _punteroDentro = false;
  bool _arrastrando = false;

  int get _totalImagenes => widget.imagenes.length;

  int get _paginaInicial => _totalImagenes * _vueltasIniciales;

  @override
  void initState() {
    super.initState();

    _paginaVirtualActual = _paginaInicial;
    _pageController = PageController(initialPage: _paginaVirtualActual);

    _programarAutoavance();
  }

  @override
  void didUpdateWidget(covariant CarruselImagenes oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Si cambia la lista de imágenes, reiniciamos el carrusel.
    if (!listEquals(oldWidget.imagenes, widget.imagenes)) {
      _temporizador?.cancel();

      final controladorAnterior = _pageController;

      _paginaVirtualActual = _paginaInicial;
      _pageController = PageController(initialPage: _paginaVirtualActual);

      // Esperamos a que el PageView utilice el controlador nuevo.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controladorAnterior.dispose();
      });

      _programarAutoavance();
    } else if (oldWidget.autoAvance != widget.autoAvance ||
        oldWidget.intervaloAutoAvance != widget.intervaloAutoAvance) {
      _programarAutoavance();
    }
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  /// Programa el siguiente cambio automático.
  void _programarAutoavance() {
    _temporizador?.cancel();

    if (!widget.autoAvance ||
        _totalImagenes < 2 ||
        _punteroDentro ||
        _arrastrando) {
      return;
    }

    _temporizador = Timer(widget.intervaloAutoAvance, _avanzarAutomaticamente);
  }

  /// Avanza automáticamente a la siguiente imagen.
  void _avanzarAutomaticamente() {
    if (!mounted) return;

    if (!_pageController.hasClients) {
      _programarAutoavance();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  /// Avanza o retrocede una imagen mediante los botones.
  void _cambiarPagina(int direccion) {
    if (!_pageController.hasClients) return;

    _temporizador?.cancel();

    if (direccion > 0) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  /// Salta a la imagen seleccionada mediante los indicadores.
  void _irAImagen(int indice) {
    if (!_pageController.hasClients || _totalImagenes < 2) return;

    _temporizador?.cancel();

    final paginaActual = _pageController.page?.round() ?? _paginaVirtualActual;

    final indiceActual = paginaActual % _totalImagenes;

    final pasosAdelante =
        (indice - indiceActual + _totalImagenes) % _totalImagenes;

    // Elegimos el recorrido más corto.
    final desplazamiento = pasosAdelante <= _totalImagenes / 2
        ? pasosAdelante
        : pasosAdelante - _totalImagenes;

    if (desplazamiento == 0) {
      _programarAutoavance();
      return;
    }

    _pageController.animateToPage(
      paginaActual + desplazamiento,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  /// Actualiza el indicador de la imagen actual.
  void _alCambiarPagina(int pagina) {
    if (!mounted) return;

    setState(() {
      _paginaVirtualActual = pagina;
    });

    _programarAutoavance();
  }

  /// Pausa el temporizador cuando el ratón entra en el carrusel.
  void _alEntrarPuntero(PointerEnterEvent event) {
    _punteroDentro = true;
    _temporizador?.cancel();
  }

  /// Reactiva el temporizador cuando el ratón sale.
  void _alSalirPuntero(PointerExitEvent event) {
    _punteroDentro = false;
    _programarAutoavance();
  }

  /// Gestiona la pausa durante el desplazamiento manual.
  bool _gestionarDesplazamiento(ScrollNotification notificacion) {
    if (notificacion is ScrollStartNotification &&
        notificacion.dragDetails != null) {
      _arrastrando = true;
      _temporizador?.cancel();
    } else if (notificacion is ScrollEndNotification) {
      _arrastrando = false;
      _programarAutoavance();
    }

    return false;
  }

  /// Construye una imagen con un mensaje alternativo si falla su carga.
  Widget _construirImagen(String ruta) {
    return Image.asset(
      ruta,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.blueGrey.shade50,
          alignment: Alignment.center,
          child: const Icon(Icons.image_not_supported_outlined, size: 48),
        );
      },
    );
  }

  /// Construye los botones de navegación.
  Widget _construirBoton({
    required IconData icono,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
        fixedSize: const Size(44, 44),
        shape: const CircleBorder(),
      ),
      icon: Icon(icono, size: 28),
    );
  }

  /// Construye los indicadores seleccionables.
  Widget _construirIndicadores(BuildContext context) {
    final paginaActual = _paginaVirtualActual % _totalImagenes;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_totalImagenes, (indice) {
        final seleccionada = indice == paginaActual;

        return IconButton(
          tooltip: 'Mostrar imagen ${indice + 1}',
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: () => _irAImagen(indice),
          icon: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: seleccionada ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: seleccionada
                  ? Theme.of(context).colorScheme.primary
                  : Colors.blueGrey.shade300,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Si no hay imágenes, mostramos un contenido alternativo.
    if (_totalImagenes == 0) {
      return SizedBox(
        height: widget.altura,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 48),
        ),
      );
    }

    return MouseRegion(
      onEnter: _alEntrarPuntero,
      onExit: _alSalirPuntero,
      child: Column(
        children: [
          SizedBox(
            height: widget.altura,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Si solo existe una imagen, no necesitamos PageView.
                  if (_totalImagenes == 1)
                    _construirImagen(widget.imagenes.first)
                  else
                    ScrollConfiguration(
                      behavior: const MaterialScrollBehavior().copyWith(
                        dragDevices: {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                        },
                      ),
                      child: NotificationListener<ScrollNotification>(
                        onNotification: _gestionarDesplazamiento,
                        child: PageView.builder(
                          controller: _pageController,
                          onPageChanged: _alCambiarPagina,
                          // Sin itemCount: permite desplazamiento continuo.
                          itemBuilder: (context, index) {
                            final indiceImagen = index % _totalImagenes;

                            return _construirImagen(
                              widget.imagenes[indiceImagen],
                            );
                          },
                        ),
                      ),
                    ),

                  // Botón para retroceder.
                  if (_totalImagenes > 1)
                    Positioned(
                      left: 10,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _construirBoton(
                          icono: Icons.chevron_left,
                          tooltip: 'Imagen anterior',
                          onPressed: () => _cambiarPagina(-1),
                        ),
                      ),
                    ),

                  // Botón para avanzar.
                  if (_totalImagenes > 1)
                    Positioned(
                      right: 10,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: _construirBoton(
                          icono: Icons.chevron_right,
                          tooltip: 'Imagen siguiente',
                          onPressed: () => _cambiarPagina(1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Indicadores debajo de las imágenes.
          if (_totalImagenes > 1) ...[
            const SizedBox(height: 8),
            _construirIndicadores(context),
          ],
        ],
      ),
    );
  }
}
