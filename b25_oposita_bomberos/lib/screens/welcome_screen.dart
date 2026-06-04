import 'package:b25_oposita_bomberos/core/app_buttonstyle.dart';
import 'package:b25_oposita_bomberos/screens/login_screen.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo temático de bombero
          Image.asset(
            'assets/fondo_bombero.jpg', // Asegúrate de agregar esta imagen en tu carpeta de assets
            fit: BoxFit.cover,
          ),
          Container(
            color: Colors.black.withOpacity(
              0.5,
            ), // oscurece un poco para mejor visibilidad del texto
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Oposita Bombero',

                style: TextStyle(
                  color: Color(0xFFF5F5F5),
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                style:
                    AppButtonstyle.botonInicio(), //se trae el estilo del boton de app_buttonstyle para dejar el codigo mas limpio

                child: Text(
                  'Comenzar',
                  style: TextStyle(fontSize: 18, color: Color(0xFFF5F5F5)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginScreen()),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
