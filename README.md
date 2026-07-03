# PV Réunion

Application mobile de gestion de procès-verbaux de réunions.

## Fonctionnalités

- **Création de réunions** : Titre, date, heure, lieu, type, ordre du jour, président, secrétaire
- **Gestion des participants** : Ajout de participants avec nom, prénom et fonction
- **Enregistrement des interventions** : Saisie textuelle ou dictée vocale
- **Génération de PV** : Affichage formaté du procès-verbal complet
- **Partage** : Copie du texte du PV dans le presse-papier
- **Paramètres** : Secrétaire par défaut, nom de l'association, thème sombre
- **Thème personnalisé** : Palette de couleurs bleu profond / ambré
- **Écran de démarrage** : Splash screen animé

## Technologies

- **Framework** : Flutter 3.41+
- **Langage** : Dart 3.11+
- **Base de données** : SQLite (sqflite)
- **Reconnaissance vocale** : speech_to_text
- **Stockage local** : shared_preferences

## Captures d'écran

| Accueil | Création | Séance | PV | Paramètres |
|---------|----------|--------|-----|------------|
| | | | | |

## Installation

```bash
git clone <votre-repo-url>
cd pv_reunion
flutter pub get
flutter run
```

## Build APK

```bash
flutter build apk --release --split-per-abi
```

Le fichier APK se trouve dans `build/app/outputs/flutter-apk/`.
