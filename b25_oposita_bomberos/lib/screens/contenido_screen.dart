import 'package:flutter/material.dart';

class ContenidoScreen extends StatelessWidget {
  final String titulo;
  final List<dynamic> contenido;

  const ContenidoScreen({
    super.key,
    required this.titulo,
    required this.contenido,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: contenido.length,
        itemBuilder: (context, index) {
          final item = contenido[index];

          if (item is String) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(item, style: const TextStyle(fontSize: 16)),
            );
          } else if (item is Map<String, dynamic>) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                    item.entries.map((e) {
                      return Text(
                        "${e.key.replaceAll('_', ' ')}: ${e.value}",
                        style: const TextStyle(fontSize: 14),
                      );
                    }).toList(),
              ),
            );
          } else {
            return const SizedBox.shrink(); // Por si viene un tipo desconocido
          }
        },
      ),
    );
  }
}
