
import 'package:flutter/material.dart';

class AppButtonstyle {
 static ButtonStyle botonInicio() {
    return ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFD32F2F),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

}