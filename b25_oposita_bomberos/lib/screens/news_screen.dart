import 'package:b25_oposita_bomberos/core/thememode.dart';
import 'package:b25_oposita_bomberos/screens/test_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:b25_oposita_bomberos/screens/temario_screen.dart';

// Inicialización de notificaciones
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> showNotification(String titulo) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'channel_id',
    'Noticias Bomberos',
    importance: Importance.high,
    priority: Priority.high,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    0,
    'Nueva noticia disponible',
    titulo,
    notificationDetails,
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> noticias = [];
  bool isLoading = true;
  Set<String> noticiasExistentes = {}; // Guardar IDs de noticias ya notificadas

  @override
  void initState() {
    super.initState();
    fetchNoticias();
  }

  void fetchNoticias() {
    FirebaseFirestore.instance.collection('noticias').snapshots().listen((
      snapshot,
    ) {
      setState(() {
        noticias =
            snapshot.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>?;

              return {
                'titulo':
                    data != null && data.containsKey('titulo')
                        ? data['titulo']
                        : 'Noticia sin título',
                'descripcion':
                    data != null && data.containsKey('descripcion')
                        ? data['descripcion']
                        : 'Sin descripción',
                'fecha':
                    data != null && data.containsKey('fecha')
                        ? data['fecha']
                        : null,
              };
            }).toList();
        isLoading = false;
      });

      // Detectar nuevas noticias y enviar notificación
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();

          final nuevoTitulo =
              data != null && data.containsKey('titulo')
                  ? data['titulo']
                  : 'Nueva noticia disponible';
          final nuevoId = change.doc.id;

          if (!noticiasExistentes.contains(nuevoId)) {
            showNotification(nuevoTitulo);
            noticiasExistentes.add(nuevoId);
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Noticias",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0D47A1),
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFF5F5F5),
        actions: [
          IconButton(
            icon: Icon(
              themeProvider.themeMode == ThemeMode.dark
                  ? Icons.dark_mode
                  : Icons.light_mode,
              color: Colors.black87,
            ),
            onPressed: () => themeProvider.toggleTheme(),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F5F5), Color(0xFFFFEB3B)],
            stops: [0.66, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child:
                    isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : noticias.isEmpty
                        ? const Center(
                          child: Text("No hay noticias disponibles"),
                        )
                        : ListView.builder(
                          itemCount: noticias.length,
                          itemBuilder: (context, index) {
                            final noticia = noticias[index];

                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      noticia['titulo'],
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      noticia['descripcion'],
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      noticia['fecha'] is Timestamp
                                          ? (noticia['fecha'] as Timestamp)
                                              .toDate()
                                              .toString()
                                          : noticia['fecha']?.toString() ??
                                              'Sin fecha',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[500],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TestListScreen()),
                    );
                  },
                  style: _botonEstilo(),
                  child: const Text(
                    "Test",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TemarioScreen()),
                    );
                  },
                  style: _botonEstilo(),
                  child: const Text(
                    "Temario",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  ButtonStyle _botonEstilo() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.redAccent,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
