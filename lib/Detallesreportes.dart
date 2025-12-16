

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:reportes/imprimir.dart';
import 'package:reportes/supservicios.dart';
import 'package:url_launcher/url_launcher.dart';

class DetalleReporte extends StatefulWidget {
  final Map<String, dynamic> reporte;

  const DetalleReporte({super.key, required this.reporte});

  @override
  State<DetalleReporte> createState() => _DetalleReporteState();
}

class _DetalleReporteState extends State<DetalleReporte> {
  final servicio = SupabaseService();

  final GlobalKey _mapKey = GlobalKey();

  late String estadoActual;
  bool estadoCambiado = false;

  late double lat;
  late double lng;
  late List<String> fotos;

  @override
  void initState() {
    super.initState();

    estadoActual = widget.reporte['estado'] ?? 'Pendiente';

    lat = (widget.reporte['lat'] ?? 0.0).toDouble();
    lng = (widget.reporte['lng'] ?? 0.0).toDouble();

    // Fotos
    final dynamic fotosData = widget.reporte['fotos'];
    if (fotosData == null) {
      fotos = [];
    } else if (fotosData is List) {
      fotos = fotosData.map((e) => e.toString()).toList();
    } else {
      fotos = [fotosData.toString()];
    }
  }

  Future<void> _cambiarEstado(String nuevoEstado) async {
    try {
      await servicio.actualizarEstado(widget.reporte['id'], nuevoEstado);

      setState(() {
        estadoActual = nuevoEstado;
        estadoCambiado = true;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Estado cambiado a $nuevoEstado')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al cambiar estado: $e')));
    }
  }

  /// CAPTURA EL MAPA COMO IMAGEN
  Future<Uint8List?> capturarMapa() async {
    try {
      final boundary =
          _mapKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('Error capturando mapa: $e');
      return null;
    }
  }

  Future<void> _generarPdf() async {
    try {
      final mapaBytes = await capturarMapa();
      await imprimirReporte(context, widget.reporte, mapaBytes);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al generar PDF: $e')));
    }
  }

  Future<void> _abrirMapaExterno() async {
    final maps = await MapLauncher.installedMaps;
    if (maps.isNotEmpty) {
      await maps.first.showMarker(
        coords: Coords(lat, lng),
        title: widget.reporte['tipo'] ?? 'Ubicación',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay apps de mapas instaladas')),
      );
    }
  }

  // Al salir devolvemos si hubo cambio para que la lista se refresque
  Future<bool> _onWillPop() async {
    Navigator.pop(context, estadoCambiado);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Detalle del Reporte'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, estadoCambiado),
          ),
        ),

        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: const Text(
                  'DETALLES DEL REPORTE',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              // FOLIO
              const Text(
                'Folio:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.reporte['id'] ?? 'NULL'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 10),

              // TIPO
              const Text(
                'Tipo:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.reporte['tipo'] ?? 'NULL'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),

              // OTRO TIPO
              const Text(
                'Otro tipo:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.reporte['otrotipo'] ?? 'NULL'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),

              // ESTADO (variable local)
              const Text(
                'Estado:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(estadoActual, style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 8),

              // FECHA
              const Text(
                'Fecha:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${widget.reporte['fecha']?.toString().split("T").first ?? '-'}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 16),

              // DESCRIPCIÓN
              const Text(
                'Descripción:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                widget.reporte['descripcion'] ?? 'Sin descripción',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 20),

              // FOTOS
              const Text(
                'Fotos:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              if (fotos.isNotEmpty)
                SizedBox(
                  height: 150,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: fotos.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: 10), ////////
                    itemBuilder: (context, index) {
                      final url = fotos[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          url,
                          width: 200,
                          height: 150,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image, size: 50),
                        ),
                      );
                    },
                  ),
                )
              else
                const Text('No hay fotos disponibles'),
              const SizedBox(height: 20),

              const Text(
                'Ubicación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              ///Mapa
              RepaintBoundary(
                key: _mapKey,
                child: Container(
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(lat, lng),
                        initialZoom: 16,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.miapp.reportes',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(lat, lng),
                              width: 60,
                              height: 60,
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution(
                              '© OpenStreetMap contributors',
                              onTap: () => launchUrl(
                                Uri.parse(
                                  'https://www.openstreetmap.org/copyright',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // BOTONES 
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // MAPA EXTERNO
                      Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.green.shade100,
                            radius: 26,
                            child: IconButton(
                              icon: const Icon(
                                Icons.map,
                                size: 22,
                                color: Colors.green,
                              ),
                              onPressed: _abrirMapaExterno,
                              tooltip: 'Abrir en otra app',
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text('Mapa', style: TextStyle(fontSize: 12)),
                        ],
                      ),

                      // PDF
                      Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.red.shade100,
                            radius: 26,
                            child: IconButton(
                              icon: const Icon(
                                Icons.picture_as_pdf,
                                size: 22,
                                color: Colors.red,
                              ),
                              onPressed: _generarPdf,
                              tooltip: 'Generar PDF',
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text('PDF', style: TextStyle(fontSize: 12)),
                        ],
                      ),

                      // CAMBIAR ESTADO
                      Column(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            radius: 26,
                            child: PopupMenuButton<String>(
                              onSelected: _cambiarEstado,
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'Pendiente',
                                  child: Text('Pendiente'),
                                ),
                                PopupMenuItem(
                                  value: 'En proceso',
                                  child: Text('En proceso'),
                                ),
                                PopupMenuItem(
                                  value: 'Atendido',
                                  child: Text('Atendido'),
                                ),
                              ],
                              child: const Icon(
                                Icons.edit,
                                size: 22,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text('Estado', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
