import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:reportes/detallesqlite.dart';
import 'sqlite.dart';

class PantallaHistorial extends StatefulWidget {
  @override
  _PantallaHistorialState createState() => _PantallaHistorialState();
}

class _PantallaHistorialState extends State<PantallaHistorial> {
  final db = SQLITE();
  List<Map<String, dynamic>> _reportes = [];

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  Future<void> _cargarReportes() async {
    final datos = await db.obtenerReportes();
    setState(() {
      _reportes = datos;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Historial de Reportes")),
      body: _reportes.isEmpty
          ? Center(child: Text("No hay reportes guardados"))
          : ListView.builder(
              itemCount: _reportes.length,
              itemBuilder: (context, index) {
                final r = _reportes[index];
                List fotos = [];
                try {
                  fotos = json.decode(r['fotos']);
                } catch (_) {}

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => VistaReporteLocal(data: r),
                      ),
                    );
                  },

                  child: Card(
                    margin: EdgeInsets.all(10),

                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tipo: ${r['tipo']}',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('Otro Tipo: ${r['otrotipo']}'),
                          Text('Descrición: ${r['descripcion']}'),
                          Text('Ubicación: ${r['lat']}, ${r['lng']}'),
                          SizedBox(height: 8),
                          fotos.isNotEmpty
                              ? SizedBox(
                                  height: 100,
                                  child: ListView.builder(
                                    itemCount: fotos.length,
                                    itemBuilder: (context, i) {
                                      return Padding(
                                        padding: EdgeInsets.only(right: 8),
                                        child: Image.file(
                                          File(fotos[i]),
                                          width: 100,
                                          height: 100,
                                          fit: BoxFit.cover,
                                        ),
                                      );
                                    },
                                  ),
                                )
                              : Text('Sin fotos'),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
