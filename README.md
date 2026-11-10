# delivery

A new Flutter project.

## Versión de Flutter (obligatoria)

Este proyecto se compila con **Flutter 3.10.6 · Dart 3.0.6** (canal stable). Es la versión
soportada; con versiones anteriores `flutter pub get` falla por conflictos de dependencias.

- **Plataformas soportadas:** Android e iOS. La web está **fuera de soporte** (el paquete
  transitivo `cached_network_image_web` no compila en el `dart:ui_web` de 3.10.6).
- Decisión y motivos: `knowledge/tech/decisions/ADR-0001-flutter-version-del-proyecto.md`.

```bash
flutter --version   # debe reportar 3.10.6 / Dart 3.0.6
flutter pub get
flutter run          # Android/iOS
flutter build apk --debug
```

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
