import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:b25_oposita_bomberos/core/thememode.dart';

class TestScreen extends StatefulWidget {
  final String title;
  final String testId;

  const TestScreen({super.key, required this.testId, required this.title});

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  List<Map<String, dynamic>> preguntas = [];
  List<int> respuestasSeleccionadas = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTest();
  }

  Future<void> _loadTest() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection('tests')
              .where('nombre', isEqualTo: widget.title.trim())
              .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        setState(() {
          preguntas = List<Map<String, dynamic>>.from(data['preguntas']);
          respuestasSeleccionadas = List.filled(preguntas.length, -1);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se encontró el test.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar el test: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _selectAnswer(int preguntaIndex, int opcionIndex) {
    setState(() {
      respuestasSeleccionadas[preguntaIndex] = opcionIndex;
    });
  }

  void _finalizarTest() async {
    final usuarioId = FirebaseAuth.instance.currentUser!.uid;
    final testIdSnapshot =
        await FirebaseFirestore.instance
            .collection('tests')
            .where('nombre', isEqualTo: widget.title.trim())
            .get();
    final testId = testIdSnapshot.docs.first.id;

    int aciertos = 0;
    int fallos = 0;
    for (int i = 0; i < preguntas.length; i++) {
      if (respuestasSeleccionadas[i] == -1) continue;
      if (respuestasSeleccionadas[i] == preguntas[i]['correcta']) {
        aciertos++;
      } else {
        fallos++;
      }
    }
    final porcentaje =
        (aciertos + fallos) > 0 ? (aciertos / (aciertos + fallos)) * 100 : 0.0;

    await FirebaseFirestore.instance.collection('resultados').add({
      'usuario_id': FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuarioId),
      'test_id': FirebaseFirestore.instance.collection('tests').doc(testId),
      'aciertos': aciertos,
      'fallos': fallos,
      'porcentaje': porcentaje,
      'fecha_realizacion': FieldValue.serverTimestamp(),
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => ResultadosScreen(
              aciertos: aciertos,
              fallos: fallos,
              porcentaje: porcentaje,
              preguntas: preguntas,
              respuestasSeleccionadas: respuestasSeleccionadas,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final testCompletado = !respuestasSeleccionadas.contains(-1);

    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: _buildAppBar(context, themeProvider),
      body: Container(
        decoration: _buildGradientBackground(themeProvider),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ScrollConfiguration(
              behavior: _NoScrollbarBehavior(),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: preguntas.length + (testCompletado ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == preguntas.length && testCompletado) {
                    return Center(
                      child: ElevatedButton.icon(
                        onPressed: _finalizarTest,
                        icon: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Finalizar Test",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    );
                  }

                  final pregunta = preguntas[index];
                  final opciones = List<String>.from(pregunta['opciones']);
                  final correcta = pregunta['correcta'];
                  final respuestaSeleccionada = respuestasSeleccionadas[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Theme.of(context).cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pregunta ${index + 1}/${preguntas.length}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            pregunta['pregunta'],
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          ...List.generate(opciones.length, (opcionIndex) {
                            final isSelected =
                                respuestaSeleccionada == opcionIndex;

                            return Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                title: Text(opciones[opcionIndex]),
                                leading: Icon(
                                  isSelected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_unchecked,
                                  color: isSelected ? Colors.blue : null,
                                ),
                                onTap: () => _selectAnswer(index, opcionIndex),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(BuildContext context, ThemeProvider themeProvider) {
    return AppBar(
      title: Text(
        widget.title,
        style: const TextStyle(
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
    );
  }

  BoxDecoration _buildGradientBackground(ThemeProvider themeProvider) {
    return const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFF5F5F5), Color(0xFFFFEB3B)],
        stops: [0.66, 1.0],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ),
    );
  }
}

class _NoScrollbarBehavior extends ScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class ResultadosScreen extends StatelessWidget {
  final int aciertos;
  final int fallos;
  final double porcentaje;
  final List<Map<String, dynamic>> preguntas;
  final List<int> respuestasSeleccionadas;

  const ResultadosScreen({
    super.key,
    required this.aciertos,
    required this.fallos,
    required this.porcentaje,
    required this.preguntas,
    required this.respuestasSeleccionadas,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados del Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _exportarPDF,
            color: Colors.green[700],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text('Aciertos: $aciertos'),
            Text('Fallos: $fallos'),
            Text('Porcentaje: ${porcentaje.toStringAsFixed(2)}%'),
            const SizedBox(height: 20),
            const Text(
              'Resumen por pregunta:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(preguntas.length, (index) {
              final pregunta = preguntas[index];
              final seleccion = respuestasSeleccionadas[index];
              final correcta = pregunta['correcta'];
              final opciones = List<String>.from(pregunta['opciones']);
              return Card(
                child: ListTile(
                  title: Text(pregunta['pregunta']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tu respuesta: ${opciones[seleccion]}',
                        style: TextStyle(
                          color:
                              seleccion == correcta ? Colors.green : Colors.red,
                        ),
                      ),
                      Text('Correcta: ${opciones[correcta]}'),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _exportarPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        build:
            (context) => [
              pw.Text('Resultados del Test', style: pw.TextStyle(fontSize: 24)),
              pw.SizedBox(height: 20),
              pw.Text('Aciertos: $aciertos'),
              pw.Text('Fallos: $fallos'),
              pw.Text('Porcentaje: ${porcentaje.toStringAsFixed(2)}%'),
              pw.SizedBox(height: 20),
              ...List.generate(preguntas.length, (index) {
                final pregunta = preguntas[index];
                final seleccion = respuestasSeleccionadas[index];
                final correcta = pregunta['correcta'];
                final opciones = List<String>.from(pregunta['opciones']);
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('${index + 1}. ${pregunta['pregunta']}'),
                    pw.Text(
                      'Tu respuesta: ${opciones[seleccion]}',
                      style: pw.TextStyle(
                        color:
                            seleccion == correcta
                                ? PdfColors.green
                                : PdfColors.red,
                      ),
                    ),
                    pw.Text('Correcta: ${opciones[correcta]}'),
                    pw.Divider(),
                  ],
                );
              }),
            ],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }
}
