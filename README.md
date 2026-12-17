# OpositaBomberos

Aplicación móvil en Flutter para preparar oposiciones de bomberos: temario, tests de práctica y noticias, con cuenta de usuario.

## Funcionalidades

- Registro e inicio de sesión con Firebase Authentication
- Temario de la oposición organizado por contenidos
- Tests de práctica con selección de test
- Sección de noticias
- Notificaciones push (Firebase Messaging) y notificaciones locales
- Generación e impresión de documentos PDF

## Tecnologías

- **Flutter / Dart** — aplicación multiplataforma
- **Firebase** — Authentication, Cloud Firestore, Realtime Database y Messaging
- **Provider** — gestión de estado
- **http** — consumo de APIs REST
- **pdf / printing** — generación de documentos

## Estructura del proyecto

```
lib/
  core/       Colores, estilos de botón y tema de la app
  screens/    Welcome, login, registro, temario, tests, contenido y noticias
  services/   Servicio de autenticación
  main.dart
```

## Cómo ejecutarlo

```bash
flutter pub get
flutter run
```

Requiere un proyecto de Firebase configurado (`firebase_options.dart` ya está incluido en el repo).

## Capturas

<!-- Añade aquí 2-3 capturas de pantalla o un vídeo corto de 1 minuto usando la app. -->

## Autor

Manuel Lara Serrano — [GitHub](https://github.com/ManuLara11)
