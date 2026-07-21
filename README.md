# joc_lector

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Compilació web de producció

L'aplicació es publica davall de `/lectures/app/`. Cal conservar esta ruta
base perquè el manifest, el bootstrap i la resta d'actius es resolguen bé:

```sh
flutter build web --release --base-href /lectures/app/
```
