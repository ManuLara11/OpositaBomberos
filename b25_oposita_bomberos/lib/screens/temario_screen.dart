import 'package:b25_oposita_bomberos/core/thememode.dart';
import 'package:b25_oposita_bomberos/screens/contenido_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// Inicialización de notificaciones
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> showNotification(String titulo) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'channel_id',
    'Nuevo Temario',
    importance: Importance.high,
    priority: Priority.high,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  await flutterLocalNotificationsPlugin.show(
    0,
    'Nuevo temario disponible',
    titulo,
    notificationDetails,
  );
}

// IDs notificados para evitar duplicados
Set<String> temariosExistentes = {};

class TemarioScreen extends StatelessWidget {
  const TemarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Temario Bombero",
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
        child: StreamBuilder<QuerySnapshot>(
          stream:
              FirebaseFirestore.instance
                  .collection('temario')
                  .orderBy('bloque')
                  .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text("Error cargando temario"));
            }

            final temarioDocs = snapshot.data?.docs ?? [];

            // Notificaciones por nuevos temas
            if (snapshot.hasData && snapshot.data!.docChanges.isNotEmpty) {
              for (var change in snapshot.data!.docChanges) {
                if (change.type == DocumentChangeType.added) {
                  final data = change.doc.data() as Map<String, dynamic>?;
                  final nuevoTitulo = data?['titulo'] ?? 'Nuevo Temario';
                  final nuevoId = change.doc.id;

                  if (!temariosExistentes.contains(nuevoId)) {
                    showNotification(nuevoTitulo);
                    temariosExistentes.add(nuevoId);
                  }
                }
              }
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: temarioDocs.length,
                  itemBuilder: (context, index) {
                    final data =
                        temarioDocs[index].data() as Map<String, dynamic>?;

                    final titulo = data?['titulo'] ?? 'Sin título';
                    final bloque =
                        data?['bloque']?.toString() ?? 'Bloque desconocido';

                    // Asegurar que el contenido sea List<dynamic>
                    List<dynamic> contenido = [];
                    if (data?['contenido'] != null) {
                      final raw = data!['contenido'];
                      if (raw is List) {
                        contenido = raw;
                      } else {
                        contenido = [raw];
                      }
                    }

                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        leading: const Icon(
                          Icons.local_fire_department,
                          color: Colors.red,
                        ),
                        title: Text(
                          titulo,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        trailing: Text(
                          bloque,
                          style: const TextStyle(color: Colors.blueAccent),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => ContenidoScreen(
                                    titulo: titulo,
                                    contenido: contenido,
                                  ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
