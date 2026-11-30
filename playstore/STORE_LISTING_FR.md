# Pack de Publication Google Play Store — Lueur

## 1. Fiche du Store (prête à copier-coller dans Google Play Console)

- **Nom de l’application :** `Lueur`
- **Identifiant du package :** `com.missimahu.lueur` *(vérifié disponible sur Google Play)*
- **Catégorie :** `Productivité` *(ou `Style de vie`)*
- **Email de contact développeur :** `missimahu616@gmail.com`
- **Site web :** `https://missimahu05.github.io/Lueur/`
- **Politique de confidentialité :** `https://missimahu05.github.io/Lueur/privacy.html`

### Description courte (79 / 80 caractères)
```text
Citations, habitudes, focus et 6 widgets interactifs pour votre écran d’accueil
```

### Description complète
```text
Lueur transforme votre écran d’accueil Android en un espace calme de clarté et de régularité.

Contrairement aux applications surchargées de notifications et de publicités, Lueur privilégie la lecture, la constance et l’action directe depuis vos widgets natifs.

SIX WIDGETS INTERACTIFS SUR VOTRE ÉCRAN D’ACCUEIL
• Citation contextuelle : s’adapte à l’heure de la journée, à votre humeur ou affiche l’extrait d’une capsule temporelle ouverte.
• Habitudes & séries : cochez vos trois routines prioritaires sans ouvrir l’application.
• Objectif mesurable : suivez votre hydratation, votre lecture ou votre entraînement et incrémentez d’un simple geste.
• Focus & Jalon : lancez un minuteur Pomodoro et gardez votre prochain compte à rebours sous les yeux.
• Classement de groupe : suivez vos défis collectifs et ajoutez votre progression en direct.
• Photo & Mantra : affichez une image de votre galerie habillée de votre phrase personnelle.

QUATRE PILIERS AU QUOTIDIEN
• Habitudes : routines du matin et du soir, séries, records et compteurs d’abstinence.
• Focus : minuteur Pomodoro (15, 25 ou 45 min), priorités du jour et jalons J- / J+.
• Mental : respiration carrée guidée 4-4-4-4, suivi d’humeur adaptatif et carnet de gratitude.
• Corps : suivi des pas, temps d’effort, sommeil et objectifs mesurables.

STUDIO WIDGETS & CAPSULES TEMPORELLES
• 6 atmosphères soignées (Papier Ivoire, Encre & Cuivre, Pin Boréal, Lin & Argile, Cèdre Chaud, Brume Nordique).
• 3 styles typographiques (Éditorial, Moderne, Mono), opacité et arrondi réglables.
• Capsules temporelles : écrivez une lettre à votre futur vous et épinglez son extrait sur votre widget une fois débloquée.

RESPECT TOTAL DE LA VIE PRIVÉE
• 100 % hors-ligne et local sur votre appareil.
• Aucun compte obligatoire, zéro publicité, zéro traceur.
```

---

## 2. Déclaration « Sécurité des données » (Data Safety — Play Console)
- **Votre application collecte-t-elle ou partage-t-elle des données utilisateur ?** → **Non**
- **L’application contient-elle des annonces ?** → **Non**
- **Accès restreint (compte requis pour tester) ?** → **Non, toutes les fonctionnalités sont accessibles sans connexion**

---

## 3. Assets graphiques générés dans ce dossier
- **Icône haute résolution (512×512 PNG) :** `playstore/play_store_icon_512.png`
- **Image de présentation / Feature Graphic (1024×500 PNG) :** `playstore/feature_graphic_1024x500.png`
- **Bundle signé prêt à importer :** `build/app/outputs/bundle/release/app-release.aab`

---

## 4. Clé de signature (IMPORTANT — À SAUVEGARDER)
- **Keystore :** `~/.keys/lueur-upload-keystore.jks`
- **Configuration locale (ignorée par Git) :** `android/key.properties`
- Conservez une copie de `~/.keys/lueur-upload-keystore.jks` et de `android/key.properties` dans un coffre-fort sécurisé (ex. gestionnaire de mots de passe ou clé USB chiffrée) : elle sera nécessaire pour publier toutes les futures mises à jour sur Google Play.

---

## 5. Checklist de publication Google Play Console
1. Créer un compte développeur sur `play.google.com/console` (frais unique 25 $).
2. Créer l’application **Lueur** (Langue par défaut : Français).
3. Importer `playstore/play_store_icon_512.png`, `playstore/feature_graphic_1024x500.png` et 4 à 6 captures d’écran prises sur votre Samsung Galaxy S23 (Flux, Aujourd’hui, Studio Widgets, Défis, Capsules).
4. Renseigner l’URL de confidentialité : `https://missimahu05.github.io/Lueur/privacy.html`.
5. Créer une release (Test fermé puis Production) et importer `build/app/outputs/bundle/release/app-release.aab`.
   *(Note : si Google Play indique que `com.lueur.app` est déjà réservé par un autre éditeur, modifiez `applicationId` dans `android/app/build.gradle.kts`, ex. `com.missimahu.lueur`, puis relancez `flutter build appbundle --release`.)*
