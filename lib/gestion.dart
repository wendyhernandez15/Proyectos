import 'package:flutter/material.dart';
import 'package:reportes/supservicios.dart';
import 'package:reportes/filtros.dart';
import 'listareportes.dart';

class PantallaGestion extends StatefulWidget {
  @override
  State<PantallaGestion> createState() => _PantallaGestionState();
}

class _PantallaGestionState extends State<PantallaGestion> {
  final servicio = SupabaseService();
  List<dynamic> reportes = [];
  List<dynamic> filtrados = [];

  @override
  void initState() {
    super.initState();
    _cargarReportes();
  }

  Future<void> _cargarReportes() async {
    final data = await servicio.obtenerReportes();
    setState(() {
      reportes = data;
      filtrados = data;
    });
  }

  void _filtrar({
    String? tipo,
    String? folio,
    String? year,
    String? mes,
    String? estado,
  }) {
    setState(() {
      filtrados = reportes.where((r) {
        final coincideTipo =
            tipo == null || tipo.isEmpty || r['tipo'].toString().contains(tipo);
        final coincideFolio =
            folio == null ||
            folio.isEmpty ||
            r['id'].toString().contains(folio);
        final fechaReporte = DateTime.tryParse(r['fecha'].toString());
        final coincideYear =
            year == null ||
            year.isEmpty ||
            (fechaReporte != null && fechaReporte.year.toString() == year);
        final coincideMes =
            mes == null ||
            mes.isEmpty ||
            (fechaReporte != null &&
                fechaReporte.month == _nombreMesANumero(mes));
        final coincideEstado =
            estado == null || estado.isEmpty || r['estado'] == estado;
        return coincideTipo &&
            coincideFolio &&
            coincideYear &&
            coincideMes &&
            coincideEstado;
      }).toList();
    });
  }

  int _nombreMesANumero(String nombreMes) {
    final meses = {
      'Enero': 1,
      'Febrero': 2,
      'Marzo': 3,
      'Abril': 4,
      'Mayo': 5,
      'Junio': 6,
      'Julio': 7,
      'Agosto': 8,
      'Septiembre': 9,
      'Octubre': 10,
      'Noviembre': 11,
      'Diciembre': 12,
    };
    return meses[nombreMes] ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Gestión de Reportes")),
      body: Column(
        children: [
          FiltroReportes(onFiltrar: _filtrar),
          Expanded(
            flex: 3,
            child: ListaReportes(
              reportes: filtrados,
              onActualizar: _cargarReportes,
            ),
          ),
        ],
      ),
    );
  }
}
