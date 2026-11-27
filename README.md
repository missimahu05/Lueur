# Lueur

Application mobile native Flutter de motivation, d’habitudes et de focus quotidien, centrée sur des **widgets d’écran d’accueil interactifs et personnalisables**.

## Fonctionnalités

- **Flux éditorial immersif** : lecture verticale plein écran, filtres par thème (`Mental`, `Corps`, `Focus`, `Habitudes`, `Favoris`), ajout de citations personnelles, partage natif et épinglage direct vers le widget.
- **Aujourd’hui (4 Piliers)** :
  - *Habitudes* : routines matin/après-midi/soir, séries, records et compteurs d’abstinence.
  - *Focus* : minuteur Pomodoro interactif (`15 / 25 / 45 min`), priorités du jour et jalons (`J-` / `J+`).
  - *Mental* : respiration carrée guidée `4-4-4-4`, suivi d’humeur adaptatif et carnet de gratitude.
  - *Corps* : suivi pas / entraînement / sommeil et objectifs mesurables incrémentables.
- **6 widgets Android natifs interactifs (`Kotlin AppWidgetProvider`)** synchronisés bidirectionnellement avec Flutter :
  1. Citation contextuelle (Matin / Après-midi / Soir / Capsule)
  2. Habitudes & séries (cases à cocher directes)
  3. Objectif & progression (`+` et changement d’objectif)
  4. Focus Pomodoro & jalon `J-` / `J+`
  5. Classement de groupe
  6. Photo personnelle & mantra
- **Studio Widgets** : 6 atmosphères (Papier Ivoire, Encre & Cuivre, Pin Boréal, Lin & Argile, Cèdre Chaud, Brume Nordique), typographies (`Lora`, `Plus Jakarta Sans`, `JetBrains Mono`), opacité, arrondi et épinglage natif.
- **Défis & Capsules temporelles** : défis personnels, classements de groupe et lettres scellées adressées à votre futur vous.

## Développement & Build

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build appbundle --release
```
