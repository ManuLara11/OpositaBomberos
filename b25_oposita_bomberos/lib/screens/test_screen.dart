import 'dart:io';
import 'dart:math';
import 'package:b25_oposita_bomberos/core/thememode.dart';
import 'package:b25_oposita_bomberos/screens/selected_test_screen.dart'
    show TestScreen;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:b25_oposita_bomberos/screens/selected_test_screen.dart';

// Inicialización de notificaciones
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> showNotification(String titulo) async {
  const androidDetails = AndroidNotificationDetails(
    'channel_id',
    'Nuevos Tests',
    importance: Importance.high,
    priority: Priority.high,
  );

  const notificationDetails = NotificationDetails(android: androidDetails);

  await flutterLocalNotificationsPlugin.show(
    0,
    'Nuevo test disponible',
    titulo,
    notificationDetails,
  );
}

// Conjunto de IDs ya notificados
Set<String> testsExistentes = {};

class TestListScreen extends StatelessWidget {
  TestListScreen({super.key});

  void _startTest(BuildContext context, String testId, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TestScreen(testId: testId, title: title),
      ),
    );
  }

  void _startRandomTest(
    BuildContext context,
    List<QueryDocumentSnapshot> tests,
  ) {
    if (tests.isNotEmpty) {
      final randomIndex = Random().nextInt(tests.length);
      final selected = tests[randomIndex];
      final data = selected.data() as Map<String, dynamic>;
      final title = data['nombre'] ?? 'Test sin nombre';
      _startTest(context, selected.id, title);
    }
  }

  Future<void> _generatePDF(
    BuildContext context,
    List<String> testTitles,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build:
            (pw.Context context) => [
              pw.Header(level: 0, child: pw.Text('Listado de Tests')),
              ...testTitles.map((title) => pw.Bullet(text: title)),
            ],
      ),
    );

    try {
      final output = await getTemporaryDirectory();
      final file = File("${output.path}/tests.pdf");
      await file.writeAsBytes(await pdf.save());
      await Printing.layoutPdf(onLayout: (format) async => pdf.save());
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error al generar el PDF: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Test Para Repaso De Temario",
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
          stream: FirebaseFirestore.instance.collection('tests').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final tests = snapshot.data!.docs;
            final testTitles = <String>[];

            for (var doc in tests) {
              final data = doc.data() as Map<String, dynamic>?;
              final titulo = data?['nombre'] ?? 'Test sin nombre';
              testTitles.add(titulo);

              if (snapshot.data!.docChanges.any(
                (change) =>
                    change.type == DocumentChangeType.added &&
                    change.doc.id == doc.id &&
                    !testsExistentes.contains(doc.id),
              )) {
                showNotification(titulo);
                testsExistentes.add(doc.id);
              }
            }

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _startRandomTest(context, tests),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(
                          Icons.shuffle,
                          color: Color(0xFFF5F5F5),
                        ),
                        label: const Text(
                          "Test Aleatorio",
                          style: TextStyle(
                            fontSize: 18,
                            color: Color(0xFFF5F5F5),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                      Expanded(
                        child: ListView.builder(
                          itemCount: tests.length,
                          itemBuilder: (context, index) {
                            final doc = tests[index];
                            final data = doc.data() as Map<String, dynamic>?;
                            final title = data?['nombre'] ?? 'Test sin nombre';
                            return Card(
                              elevation: 4,
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.local_fire_department,
                                  color: Color(0xFFD32F2F),
                                ),
                                title: Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color:
                                        Theme.of(
                                          context,
                                        ).textTheme.bodyLarge?.color,
                                  ),
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                ),
                                onTap: () => _startTest(context, doc.id, title),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
