import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Servicio centralizado para manejar autenticación y acceso a datos de usuario
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Método para registrar un usuario con Firebase Authentication y guardarlo en Firestore
  Future<User?> registerUser({
    required String email,
    required String password,
    required String name,
  }) async {
    UserCredential credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    //Guardamos los datos en la colección 'usuarios'

    await _firestore.collection('usuarios').doc(user!.uid).set({
      'uid': user.uid,
      'email': user.email,
      'nombre': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  /// Método para iniciar sesión con email y password
  Future<User?> loginUser(String email, String password) async {
    UserCredential credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  //cerrar sesión
  Future<void> logoutUser() async {
    await _auth.signOut();
  }
}
