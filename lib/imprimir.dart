import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> imprimirReporte(
  BuildContext context,
  Map<String, dynamic> r,
  Uint8List? mapaBytes,
) async {
  final pdf = pw.Document();
  final logo = await imageFromAssetBundle('assets/imagen.png');

  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Generando PDF del reporte...')));

  final id = r['id']?.toString() ?? 'S/F';
  final tipo = r['tipo'] ?? '';
  final otrotipo = r['otrotipo'] ?? '';
  final descripcion = r['descripcion'] ?? '';
  final estado = r['estado'] ?? '';
  final String fechaParaMostrarSimple =
      DateTime.tryParse(
        r['fecha']?.toString() ?? '',
      )?.toString().split("T").first ??
      '-';

  final lat = (r['lat'] is num)
      ? (r['lat'] as num).toDouble()
      : double.tryParse(r['lat']?.toString() ?? '') ?? 0.0;

  final lng = (r['lng'] is num)
      ? (r['lng'] as num).toDouble()
      : double.tryParse(r['lng']?.toString() ?? '') ?? 0.0;

  List<String> fotos = [];

  if (r['fotos'] != null) {
    final data = r['fotos'];

    if (data is List) {
      fotos = data.map((e) => e.toString()).toList();
    } else if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is List) {
          fotos = decoded.map((e) => e.toString()).toList();
        } else {
          fotos = [data];
        }
      } catch (_) {
        fotos = [data];
      }
    }
  }

  final List<pw.Widget> fotosWidgets = [];

  for (final url in fotos) {
    try {
      final image = await networkImage(url);

      fotosWidgets.add(
        pw.Container(
          margin: const pw.EdgeInsets.all(5),
          width: 150,
          height: 100,
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey),
          ),
          child: pw.Image(image, fit: pw.BoxFit.cover),
        ),
      );
    } catch (_) {}
  }

  pw.ImageProvider mapaImage = mapaBytes != null
      ? pw.MemoryImage(mapaBytes)
      : logo;

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(20),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              children: [
                pw.Image(logo, height: 60, width: 50),
                pw.SizedBox(width: 20),

                pw.Text(
                  'Comisión Estatal de Caminos',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
            pw.Divider(),
            pw.SizedBox(height: 20),

            pw.Center(
              child: pw.Text(
                'Reporte de Daño Vial',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 15),

            // DETALLES DEL REPORTE
            pw.Text(
              'Folio: ',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('$id'),
            pw.SizedBox(height: 8),

            pw.Text(
              'Tipo de daño:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('$tipo'),
            pw.SizedBox(height: 8),

            pw.Text(
              'Otro tipo de daño:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('$otrotipo'),
            pw.SizedBox(height: 8),

            pw.Text(
              'Descripción:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(descripcion),
            pw.SizedBox(height: 12),

            pw.Text(
              'Estado:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(estado),
            pw.SizedBox(height: 12),

            pw.Text(
              'Fecha:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(fechaParaMostrarSimple),
            pw.SizedBox(height: 12),

            pw.Text(
              'Fotografías:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),

            fotosWidgets.isNotEmpty
                ? pw.Wrap(spacing: 8, runSpacing: 8, children: fotosWidgets)
                : pw.Text('No hay fotografías disponibles'),

            pw.Text(
              'Ubicación:',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}'),

            pw.SizedBox(height: 10),

            pw.Container(
              width: 550,
              height: 300,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
              ),
              child: pw.Image(mapaImage, fit: pw.BoxFit.cover),
            ),

            pw.SizedBox(height: 6),
            pw.Text(
              'Mapa © OpenStreetMap contributors',
              style: pw.TextStyle(fontSize: 9, color: PdfColors.grey),
            ),
          ],
        );
      },
    ),
  );
  await Printing.sharePdf(bytes: await pdf.save(), filename: 'reporte_$id.pdf');
}
