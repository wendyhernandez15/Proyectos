import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:reportes/gestion.dart';
import 'package:reportes/historial.dart';
import 'package:reportes/login.dart';
import 'package:reportes/reportes.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  await Supabase.initialize(
    url: 'https://hylyuycmllocberlndxs.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imh5bHl1eWNtbGxvY2JlcmxuZHhzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkyODEzNTYsImV4cCI6MjA3NDg1NzM1Nn0.X4HMx4qrK_wulSgqpOW6-yxMVtNpe7svr0585v52i1g',
  );
  runApp(ReporteBachesApp());
}

class ReporteBachesApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Reporte de Baches',

      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',

      routes: {
        '/': (context) => PantallaPrincipal(),
        '/reporte': (context) => PantallaReporte(),
        '/login': (context) => LoginPage(),
        '/gestion': (context) => PantallaGestion(),
        '/historial': (context) => PantallaHistorial(),
      },
    );
  }
}

class PantallaPrincipal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sistema de Reporte de Baches'),

        actions: [
          IconButton(
            icon: Icon(Icons.login),
            onPressed: () {
              Navigator.pushNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/cen5.png"),
            fit: BoxFit.cover,
          ),
        ),

        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 50),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Image.asset('assets/imagen.png'),

                SizedBox(height: 50),

                Text(
                  'Bienvenido a Reporte de Baches',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 50),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/reporte');
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF66BB6A),
                    minimumSize: Size(350, 50),
                  ),

                  child: Text(
                    'Hacer Reporte',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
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
