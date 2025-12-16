import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  Future<List<dynamic>> obtenerReportes() async {
    try {
      final response = await supabase
          .from('report')
          .select(
            'id, tipo, otrotipo, descripcion, estado, lat, lng, fecha, fotos',
          )
          .order('id', ascending: false);

      return response;
    } catch (e) {
      print("Error al obtener reportes: $e");
      return [];
    }
  }

  Future<void> actualizarEstado(int id, String nuevoEstado) async {
    try {
      await supabase
          .from('report')
          .update({'estado': nuevoEstado})
          .eq('id', id);
    } catch (e) {
      print("Error al actualizar estado: $e");
    }
  }

  Future<void> insertarReporte({
    required String tipo,
    String? otroTipo,
    required String descripcion,
    required double lat,
    required double lng,
    required String fecha,
    required String fotoUrl,
  }) async {
    try {
      await supabase.from('report').insert({
        'tipo': tipo,
        'otrotipo': otroTipo ?? '',
        'descripcion': descripcion,
        'estado': 'Pendiente',
        'lat': lat,
        'lng': lng,
        'fecha': fecha,
        'fotos': fotoUrl,
      });
    } catch (e) {
      print("Error al insertar reporte: $e");
    }
  }
}
