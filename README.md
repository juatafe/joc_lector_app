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

## Autoria i llicència

Copyright © 2026 Juan Bautista Talens Felis.

Juan Bautista Talens Felis ha concebut, dirigit, integrat, revisat i validat el projecte amb assistència auxiliar de ferramentes d’intel·ligència artificial. El codi original de l’aplicació Flutter es distribuïx sota `GPL-3.0-only`; consulteu `LICENSE`.

## Com citar Joc Lector

Si utilitzeu Joc Lector en un treball acadèmic o professional, us agrairem que el citeu d’acord amb `CITATION.cff`. Aquesta és una petició recomanada de reconeixement acadèmic i no una condició ni una restricció addicional de la GNU GPL.
