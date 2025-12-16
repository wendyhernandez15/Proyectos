import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:reportes/sqlite.dart';

class PantallaReporte extends StatefulWidget {
  @override
  _PantallaReporteState createState() => _PantallaReporteState();
}

class _PantallaReporteState extends State<PantallaReporte> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController descripcionController = TextEditingController();
  final TextEditingController otroController = TextEditingController();
  final TextEditingController estadoController = TextEditingController();

  final supabase = Supabase.instance.client;
  final SQLITE dbHelper = SQLITE();

  String tipoSeleccionado = 'Baches';
  Position? _posicion;
  List<File> _fotos = [];

  final List<String> tipos = ['Baches', 'Deslaves', 'Otro'];

  @override
  void initState() {
    super.initState();
    _obtenerUbicacion();
  }

  Future<void> _obtenerUbicacion() async {
    bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Activa el GPS para continuar")));
      return;
    }
    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Permiso de ubicación denegado")),
        );
        return;
      }
    }
    if (permiso == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Permiso de ubicación bloqueado permanentemente"),
        ),
      );
      return;
    }
    Position posicion = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    setState(() {
      _posicion = posicion;
    });
  }

  Future<void> _seleccionarFoto(bool desdeCamara) async {
    if (_fotos.length >= 3) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Máximo 3 fotos por reporte")));
      return;
    }
    final picker = ImagePicker();
    final XFile? imagen = await picker.pickImage(
      source: desdeCamara ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 70,
    );
    if (imagen != null) {
      setState(() {
        _fotos.add(File(imagen.path));
      });
    }
  }

  Future<void> _guardarReporte() async {
    if (_posicion == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Ubicación no disponible")));
      return;
    }
    String tipo = tipoSeleccionado;
    String descripcion = descripcionController.text.trim();
    String fecha = DateTime.now().toIso8601String();
    String estado = 'Pendiente';

    String otrotipo = '';
    if (tipoSeleccionado == 'Otro') {
      otrotipo = otroController.text.trim();
    }

    if (tipo.isEmpty || descripcion.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Completa todos los campos")));
      return;
    }

    try {
      List<String> fotosUrls = [];
      for (var foto in _fotos) {
        final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";
        await supabase.storage.from('reportes_fotos').upload(fileName, foto);
        final url = supabase.storage
            .from('reportes_fotos')
            .getPublicUrl(fileName);
        fotosUrls.add(url);
      }

      await supabase.from('report').insert({
        'tipo': tipo,
        'descripcion': descripcion,
        'lat': _posicion?.latitude,
        'lng': _posicion?.longitude,
        'fotos': fotosUrls,
        'otrotipo': otrotipo,
        'estado': estado,
      });

      final sqlite = SQLITE();
      await sqlite.insertarReport(
        {
          'tipo': tipo,
          'descripcion': descripcion,
          'fecha': fecha,
          'lat': _posicion?.latitude,
          'lng': _posicion?.longitude,
          'fotos': jsonEncode(_fotos.map((f) => f.path).toList()),
          'otrotipo': otrotipo,
        },
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Reporte enviado correctamente")));

      setState(() {
        tipoSeleccionado = 'Baches';
        otroController.clear();
        descripcionController.clear();
        _fotos.clear();
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al enviar: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Realice su Reporte"), centerTitle: true),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,

          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Image.asset('assets/imagen.png', height: 100)),

                SizedBox(height: 40),

                DropdownButtonFormField<String>(
                  value: tipoSeleccionado,
                  items: tipos
                      .map(
                        (tipo) =>
                            DropdownMenuItem(value: tipo, child: Text(tipo)),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      tipoSeleccionado = value!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'Tipo de daño',
                    border: OutlineInputBorder(),
                  ),
                ),

                if (tipoSeleccionado == 'Otro')
                  Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: otroController,
                      decoration: InputDecoration(
                        labelText: 'Especificar otro tipo de daño',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                SizedBox(height: 15),
                TextField(
                  controller: descripcionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                ),

                SizedBox(height: 16),
                Text("Ubicación"),
                if (_posicion == null)
                  Text("Obteniendo ubicación...")
                else
                  Text(
                    "Lat: ${_posicion!.latitude}, Lng: ${_posicion!.longitude}",
                  ),

                SizedBox(height: 16),
                Text("Fotos (Ingrese máximo 3)"),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _seleccionarFoto(true),
                      icon: Icon(Icons.camera_alt, color: Colors.black),
                      label: Text("Cámara"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF66BB6A),
                        foregroundColor: Colors.black,
                      ),
                    ),

                    SizedBox(width: 10),

                    ElevatedButton.icon(
                      onPressed: () => _seleccionarFoto(false),
                      icon: Icon(Icons.image, color: Colors.black),
                      label: Text("Galería"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF66BB6A),
                        foregroundColor: Colors.black,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 10),
                if (_fotos.isNotEmpty)
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _fotos.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Stack(
                            children: [
                              Image.file(
                                _fotos[index],
                                height: 120,
                                width: 120,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 0,
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _fotos.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    color: Colors.black54,
                                    child: Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                SizedBox(height: 32),

                ElevatedButton(
                  onPressed: _guardarReporte,
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(350, 50),
                    backgroundColor: Color(0xFF66BB6A),
                    foregroundColor: Colors.black,
                  ),
                  child: Text('Enviar Reporte'),
                ),

                SizedBox(height: 15),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/historial');
                  },
                  child: Text('Ver Historial'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 246, 246, 246),
                    foregroundColor: const Color.fromARGB(255, 5, 42, 6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
