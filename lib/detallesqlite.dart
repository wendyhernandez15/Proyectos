import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class VistaReporteLocal extends StatefulWidget {
  final Map<String, dynamic> data;


  const VistaReporteLocal({super.key, required this.data});

  @override
  State<VistaReporteLocal> createState() => _VistaReporteLocalState();
}

class _VistaReporteLocalState extends State<VistaReporteLocal> {
  late List<String> fotos;
  late double lat;
  late double lng;

  @override
  void initState() {
    super.initState();

    // Procesar fotos guardadas en SQLite
    final raw = widget.data['fotos'];

    try {
      if (raw == null || raw == "") {
        fotos = [];
      } else {
        final decoded = jsonDecode(raw);
        fotos = List<String>.from(decoded);
      }
    } catch (_) {
      fotos = [];
    }

    // Coordenadas
    lat = (widget.data['lat'] ?? 0.0).toDouble();
    lng = (widget.data['lng'] ?? 0.0).toDouble();
  }

  Future<void> _abrirCreditosOSM() async {
    await launchUrl(
      Uri.parse("https://www.openstreetmap.org/copyright"),
      mode: LaunchMode.externalApplication,
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detalle del Reporte Local")),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                "DETALLES DEL REPORTE",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 10),

            _campo("Folio", "${widget.data['id']}"),
            _campo("Tipo", widget.data["tipo"] ?? "NULL"),
            _campo("Otro tipo", widget.data["otrotipo"] ?? "NULL"),
            _campo(
              "Descripción",
              widget.data["descripcion"] ?? "Sin descripción",
            ),
            _campo(
              "Fecha",
              widget.data["fecha"] != null
                  ? widget.data["fecha"].toString().split("T").first
                  : "SIN FECHA",
            ),

            const SizedBox(height: 20),
            const Text(
              "Fotos:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),
            fotos.isNotEmpty
                ? SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: fotos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(fotos[index]),
                            width: 150,
                            height: 150,
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),
                  )
                : const Text("No hay fotos disponibles"),

            const SizedBox(height: 25),

            const Text(
              "Ubicación:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Container(
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(lat, lng),
                    initialZoom: 16,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                      userAgentPackageName: "com.tuapp.reportes",
                    ),
                    RichAttributionWidget(
                      attributions: [
                        TextSourceAttribution(
                          "© OpenStreetMap contributors",
                          onTap: _abrirCreditosOSM,
                        ),
                      ],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(lat, lng),
                          width: 50,
                          height: 50,
                          child: const Icon(
                            Icons.location_pin,
                            size: 40,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _campo(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo + ":",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(valor, style: const TextStyle(fontSize: 18)),
        ],
      ),
    );
  }
}
