import 'package:flutter/material.dart';

class FiltroReportes extends StatefulWidget {
  final Function({
    String? folio,
    String? estado,
    String? tipo,
    String? year,
    String? mes,
  })
  onFiltrar;

  const FiltroReportes({required this.onFiltrar, super.key});

  @override
  State<FiltroReportes> createState() => _FiltroReportesState();
}

class _FiltroReportesState extends State<FiltroReportes> {
  final folioCtrl = TextEditingController();

  String? estadoSeleccionado;
  String? tipoSeleccionado;
  String? yearSeleccionado;
  String? mesSeleccionado;

  final List<String> estados = ['Todos', 'Pendiente', 'En proceso', 'Atendido'];
  final List<String> tipos = ['Todos', 'Baches', 'Deslaves', 'Otro'];
  final List<String> year = ['2025', '2024', '2023', '2022', ''];
  final List<String> meses = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  void _clearFilters() {
    setState(() {
      folioCtrl.clear();
      estadoSeleccionado = null;
      tipoSeleccionado = null;
      yearSeleccionado = null;
      mesSeleccionado = null;
    });
    _FiltroReportesState();
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: const Text("Filtrar reportes"),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: folioCtrl,
                decoration: const InputDecoration(labelText: "Folio"),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: tipoSeleccionado,
                items: tipos
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.toString())),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: "Tipo"),
                onChanged: (v) => setState(() => tipoSeleccionado = v),
              ),

              const SizedBox(height: 10),

              // FILTRO POR AÑO
              DropdownButtonFormField<String>(
                value: yearSeleccionado,
                items: year
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.toString())),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: "Año"),
                onChanged: (v) => setState(() => yearSeleccionado = v),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: mesSeleccionado,
                items: meses
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.toString())),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: "Mes"),
                onChanged: (v) => setState(() => mesSeleccionado = v),
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                value: estadoSeleccionado,
                items: estados
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e, child: Text(e.toString())),
                    )
                    .toList(),
                decoration: const InputDecoration(labelText: "Estado"),
                onChanged: (v) => setState(() => estadoSeleccionado = v),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  widget.onFiltrar(
                    folio: folioCtrl.text.isEmpty ? null : folioCtrl.text,
                    estado: estadoSeleccionado,
                    tipo: tipoSeleccionado,
                    year: yearSeleccionado,
                    mes: mesSeleccionado,
                  );
                },
                icon: const Icon(Icons.filter_alt),
                label: const Text("Aplicar filtros"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF66BB6A),
                  foregroundColor: Colors.black,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  _clearFilters();
                  widget.onFiltrar(
                    folio: folioCtrl.text.isEmpty ? null : folioCtrl.text,
                    estado: estadoSeleccionado,
                    tipo: tipoSeleccionado,
                    year: yearSeleccionado,
                    mes: mesSeleccionado,
                  );
                },
                icon: const Icon(Icons.clear),
                label: const Text('Limpiar Filtros'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF66BB6A),
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
