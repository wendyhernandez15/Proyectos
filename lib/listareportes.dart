import 'package:flutter/material.dart';
import 'package:reportes/Detallesreportes.dart';

class ListaReportes extends StatefulWidget {
  final List<dynamic> reportes;
  final Function() onActualizar;

  const ListaReportes({
    super.key,
    required this.reportes,
    required this.onActualizar,
  });

  @override
  State<ListaReportes> createState() => _ListaReportesState();
}

class _ListaReportesState extends State<ListaReportes> {
  Future<List<dynamic>> _getReportes() async {
    return widget.reportes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: _getReportes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final reportes = snapshot.data as List<dynamic>;

          if (reportes.isEmpty) {
            return const Center(child: Text('No hay reportes disponibles.'));
          }

          return ListView.builder(
            itemCount: reportes.length,
            itemBuilder: (context, i) {
              final r = reportes[i];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: ListTile(
                  title: Text("${r['tipo'] ?? 'Sin tipo'} (Folio: ${r['id']})"),
                  subtitle: Text(
                    "${r['descripcion'] ?? ''}\n"
                    "Estado: ${r['estado'] ?? 'Pendiente'}",
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),

                  onTap: () async {
                    final actualizado = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetalleReporte(reporte: r),
                      ),
                    );

                    if (actualizado == true) {
                      widget.onActualizar();
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
