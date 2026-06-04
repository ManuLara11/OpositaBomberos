
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
class AppColors {
  static const Color primary = Color.fromARGB(255, 237, 121, 89);
  static const Color secundary = Color.fromARGB(255, 188, 52, 52);
  static const Color accent = Color.fromARGB(245, 215, 40, 40);
  static const Color textColor = Color.fromARGB(255, 230, 224, 224);

  // Background
  static const Color background = Color.fromARGB(255, 207, 178, 148);
  static const Color backgroundApp1 = Color.fromARGB(255, 118, 59, 53);
  static const Color backgroundApp2 = Color(0xFF231F31);
  static const Color backgroundComponent = Color.fromARGB(255, 112, 85, 80);
  static const Color buttonGradient1 = Color.fromARGB(255, 161, 12, 2);
  static const Color buttonGradient2 = Color.fromARGB(241, 140, 34, 13);

  // Color para AppBar (azul moderno)
  static const Color appBarColor = Color.fromARGB(223, 173, 139, 52);

  // Fondo de pantallas (login, register, home)
  static const Color screenGradientTop = Color.fromARGB(
    193,
    115,
    100,
    14,
  ); // claro superior
  static const Color screenGradientBottom = Color.fromARGB(
    232,
    100,
    53,
    7,
  ); // profundo inferior

  /*
    El screenGradientBottom puedes ajustarlo si quieres que se vea más oscuro o más suave.
    Puedes experimentar con tonos como 0xFF1565C0 o 0xFF0D47A1 si lo quieres más profundo.
  */

  // Paleta opcional para pestañas del panel administrador
  static const Color adminMenuBackground = Color.fromARGB(
    255,
    243,
    9,
    32,
  ); // Rojo intenso
  static const Color adminAccent = Color.fromARGB(
    255,
    237,
    14,
    55,
  ); // Rojo claro para iconos o highlights

  // Colores opcionales adicionales para sección de administración
  static const Color adminCard = Color(0xFFF0F4FF); // Fondo suave para tarjetas
  static const Color adminHeader = Color(0xFF1B2E73); // Fondo para encabezados
  static const Color adminDivider = Color(
    0xFFB0BEC5,
  ); // Líneas separadoras suaves

  // Colores para la pestaña de Gestión, Admin Dashboard
  static const Color formLabelColor = Color.fromARGB(
    255,
    132,
    132,
    64,
  ); // Amarillo grisáceo elegante para etiquetas

  final ThemeData appTheme = ThemeData(
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
  );
}



