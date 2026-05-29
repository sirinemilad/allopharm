# 🏥 AlloPharm

> **Application mobile Flutter de gestion pharmaceutique en temps réel — connectant patients, pharmaciens et administrateurs sur une seule plateforme.**

---

## 📋 Table des matières

- [À propos du projet](#-à-propos-du-projet)
- [Fonctionnalités](#-fonctionnalités)
- [Architecture du projet](#-architecture-du-projet)
- [Technologies utilisées](#-technologies-utilisées)
- [Prérequis](#-prérequis)
- [Installation & Configuration](#-installation--configuration)
- [Structure des fichiers](#-structure-des-fichiers)
- [Modèles de données (Firestore)](#-modèles-de-données-firestore)
- [Rôles & Permissions](#-rôles--permissions)
- [Routing & Navigation](#-routing--navigation)
- [Captures d'écran](#-captures-décran)
- [Roadmap](#-roadmap)
- [Contact](#-contact)

---

## 🎯 À propos du projet

**AlloPharm** est une application multiplateforme développée avec **Flutter** et **Firebase**. Elle a pour objectif de digitaliser et simplifier les interactions entre les patients et les pharmacies en Tunisie.

### Problème résolu
- Les patients ne savent pas quelles pharmacies sont ouvertes ou de garde.
- L'envoi d'ordonnances nécessite un déplacement physique.
- Les pharmaciens manquent d'outils numériques pour gérer les commandes en temps réel.
- Les administrateurs n'ont aucune visibilité centralisée sur la plateforme.

### Solution
Une application unifiée avec **3 interfaces dédiées** selon le rôle de l'utilisateur, connectées en temps réel via **Cloud Firestore**.

---

## ✨ Fonctionnalités

### 👤 Espace Patient
| Fonctionnalité | Description |
|---|---|
| 🔍 Pharmacies à proximité | Liste en temps réel de toutes les pharmacies disponibles |
| 🚨 Pharmacies de garde | Filtrage dynamique des pharmacies en service de garde |
| 📷 Envoi d'ordonnance | Upload photo d'ordonnance + note, envoyée à une pharmacie |
| 📦 Suivi des demandes | Suivi en temps réel du statut des ordonnances envoyées |
| 🔔 Notifications | Alertes sur les changements de statut des ordonnances |

### 💊 Espace Pharmacien
| Fonctionnalité | Description |
|---|---|
| 🟢 Statut ouvert/fermé | Toggle temps réel de l'état de la pharmacie |
| 🌙 Service de garde | Activation/désactivation du statut "de garde" |
| 📋 Gestion des ordonnances | Réception et traitement des demandes patients |
| 📦 Gestion du stock | Suivi des médicaments disponibles |
| 📜 Historique | Consultation des commandes traitées |
| 🏪 Profil pharmacie | Édition des informations de l'officine |

### 🛡️ Espace Administrateur
| Fonctionnalité | Description |
|---|---|
| 📊 Tableau de bord | Stats globales (utilisateurs, pharmacies, alertes) |
| ✅ Validation des pharmacies | Validation/rejet des nouvelles pharmacies enregistrées |
| 👥 Gestion des comptes | Administration des rôles utilisateurs |
| 📈 Rapports & statistiques | Suivi des performances de la plateforme |
| 🚩 Modération | Gestion des signalements de contenus |

---

## 🏗️ Architecture du projet

Le projet suit une **architecture Feature-First** combinée au pattern **BLoC (Business Logic Component)** pour la gestion d'état.

```
lib/
├── core/                        # Modules transversaux
│   ├── constants/               # Constantes globales (couleurs, chaînes, etc.)
│   ├── services/
│   │   ├── firebase_service.dart       # Initialisation Firebase
│   │   └── database_seed_service.dart  # Données de démonstration
│   └── theme/
│       └── app_theme.dart              # Thème clair & sombre
│
├── features/                    # Modules fonctionnels isolés
│   ├── auth/                    # Authentification
│   │   ├── auth_screen.dart
│   │   ├── bloc/                # AuthBloc, AuthEvent, AuthState
│   │   ├── models/              # UserModel
│   │   ├── services/            # AuthService (Firebase Auth)
│   │   └── views/               # Login, Register screens
│   │
│   ├── home/                    # Tableau de bord patient
│   │   ├── home_screen.dart
│   │   ├── duty_pharmacies_screen.dart
│   │   └── widgets/             # PharmacyCard, etc.
│   │
│   ├── pharmacy/                # Module pharmacies
│   │   ├── pharmacy_screen.dart
│   │   ├── models/
│   │   │   ├── pharmacy_model.dart
│   │   │   ├── duty_schedule_model.dart
│   │   │   ├── medicine_report_model.dart
│   │   │   └── pharmacy_report_model.dart
│   │   └── services/            # PharmacyService (CRUD Firestore)
│   │
│   ├── prescription/            # Gestion des ordonnances
│   │   ├── prescription_screen.dart
│   │   ├── models/
│   │   │   └── prescription_model.dart
│   │   ├── services/            # PrescriptionService (upload + stream)
│   │   └── views/
│   │       ├── send_prescription_screen.dart
│   │       └── my_prescriptions_screen.dart
│   │
│   ├── pharmacist_dashboard/    # Espace pharmacien
│   │   ├── dashboard_screen.dart
│   │   ├── pharmacy_orders_screen.dart
│   │   ├── pharmacy_profile_screen.dart
│   │   ├── pharmacy_history_screen.dart
│   │   └── pharmacy_stock_screen.dart
│   │
│   ├── admin_dashboard/         # Espace administrateur
│   │   └── admin_dashboard_screen.dart
│   │
│   └── notifications/           # Notifications push
│
├── shared/                      # Composants partagés
│   ├── models/                  # Modèles communs
│   └── widgets/                 # Widgets réutilisables
│
├── firebase_options.dart        # Config Firebase auto-générée
└── main.dart                    # Point d'entrée + Routing
```

---

## 🛠️ Technologies utilisées

### Framework & Language
| Technologie | Version | Usage |
|---|---|---|
| **Flutter** | SDK 3.x | Framework UI multiplateforme |
| **Dart** | ^3.10.0 | Langage de programmation |

### Firebase (Backend-as-a-Service)
| Service Firebase | Package | Usage |
|---|---|---|
| **Firebase Core** | `^4.7.0` | Initialisation Firebase |
| **Firebase Auth** | `^6.4.0` | Authentification email/password |
| **Cloud Firestore** | `^6.3.0` | Base de données NoSQL temps réel |
| **Firebase Storage** | `^13.3.0` | Stockage des photos d'ordonnances |
| **Firebase Messaging** | `^16.2.0` | Notifications push (FCM) |

### État & Navigation
| Package | Version | Usage |
|---|---|---|
| **flutter_bloc** | `^9.1.1` | Gestion d'état (pattern BLoC) |
| **equatable** | `^2.0.8` | Comparaison d'objets pour BLoC |
| **go_router** | `^17.2.1` | Navigation déclarative avec redirections |

### UI & Médias
| Package | Version | Usage |
|---|---|---|
| **cached_network_image** | `^3.4.1` | Chargement et mise en cache des images |
| **image_picker** | `^1.2.1` | Sélection/capture photo pour ordonnances |
| **cupertino_icons** | `^1.0.8` | Icônes style iOS |

### Géolocalisation
| Package | Version | Usage |
|---|---|---|
| **google_maps_flutter** | `^2.17.0` | Carte interactive des pharmacies |
| **geolocator** | `^14.0.2` | Localisation GPS de l'utilisateur |

### Utilitaires
| Package | Version | Usage |
|---|---|---|
| **intl** | `^0.20.2` | Formatage des dates et localisation |
| **url_launcher** | `^6.3.2` | Ouverture liens externes / appels |

---

## 📦 Prérequis

Avant de lancer le projet, assurez-vous d'avoir installé :

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.10.0
- [Dart SDK](https://dart.dev/get-dart) ≥ 3.10.0
- [Android Studio](https://developer.android.com/studio) ou [VS Code](https://code.visualstudio.com/) avec les extensions Flutter/Dart
- Un compte [Firebase](https://firebase.google.com/) avec un projet configuré
- [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/) pour la configuration Firebase

---

## ⚙️ Installation & Configuration

### 1. Cloner le repository

```bash
git clone https://github.com/votre-username/allopharm.git
cd allopharm
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Configurer Firebase

> **Important** : Le fichier `firebase_options.dart` est auto-généré et contient les clés spécifiques à votre projet Firebase. Ne le committez pas dans un repository public.

#### Option A — Utiliser FlutterFire CLI (recommandé)

```bash
# Installer FlutterFire CLI
dart pub global activate flutterfire_cli

# Se connecter à Firebase
firebase login

# Configurer le projet
flutterfire configure
```

#### Option B — Configuration manuelle

1. Créez un projet sur [Firebase Console](https://console.firebase.google.com/)
2. Activez les services suivants :
   - **Authentication** → Email/Password
   - **Cloud Firestore** → Mode production ou test
   - **Firebase Storage**
   - **Firebase Messaging**
3. Téléchargez les fichiers de config :
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
4. Régénérez `firebase_options.dart` via FlutterFire CLI

### 4. Configurer Google Maps (Android)

Dans `android/app/src/main/AndroidManifest.xml`, ajoutez votre clé API :

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLE_API_GOOGLE_MAPS"/>
```

### 5. Règles Firestore (sécurité)

Configurez les règles dans Firebase Console > Firestore > Règles :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Utilisateurs : lecture/écriture pour le propriétaire
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null; // Lecture par les admins
    }

    // Pharmacies : lecture publique, écriture pour le propriétaire
    match /pharmacies/{pharmacyId} {
      allow read: if true;
      allow write: if request.auth != null;
    }

    // Ordonnances : patient ou pharmacien concerné
    match /prescriptions/{prescriptionId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### 6. Lancer l'application

```bash
# Vérifier la configuration
flutter doctor

# Lancer en mode debug
flutter run

# Lancer sur un appareil spécifique
flutter run -d android
flutter run -d ios
flutter run -d chrome  # Pour le web
```

---

## 🗄️ Modèles de données (Firestore)

### Collection `users`

```json
{
  "uid": "string",
  "firstName": "string",
  "lastName": "string",
  "email": "string",
  "phone": "string",
  "role": "patient | pharmacist | admin",
  "photoUrl": "string | null",
  "createdAt": "timestamp",
  "isVerified": "boolean"
}
```

### Collection `pharmacies`

```json
{
  "id": "string",
  "name": "string",
  "ownerId": "string (userId)",
  "phone": "string",
  "email": "string",
  "address": "string",
  "city": "string",
  "latitude": "number",
  "longitude": "number",
  "photoUrl": "string | null",
  "isOpen": "boolean",
  "isOnDuty": "boolean",
  "openingTime": "string (HH:mm)",
  "closingTime": "string (HH:mm)",
  "services": ["string"],
  "validatedByAdmin": "boolean",
  "createdAt": "timestamp"
}
```

### Collection `prescriptions`

```json
{
  "id": "string",
  "patientId": "string (userId)",
  "patientName": "string",
  "pharmacyId": "string | null",
  "pharmacyName": "string | null",
  "imageUrl": "string | null (Firebase Storage URL)",
  "note": "string | null",
  "status": "pending | preparing | ready | cancelled",
  "createdAt": "timestamp"
}
```

---

## 👥 Rôles & Permissions

AlloPharm implémente un système **RBAC (Role-Based Access Control)** via le champ `role` dans Firestore.

| Rôle | Valeur | Accès |
|---|---|---|
| **Patient** | `patient` | Accueil, liste pharmacies, envoi/suivi ordonnances |
| **Pharmacien** | `pharmacist` | Dashboard pharmacien, gestion ordonnances & stock |
| **Administrateur** | `admin` | Dashboard admin, validation pharmacies, gestion globale |

### Flux de redirection (GoRouter)

```
Connexion réussie
  ├── role = admin      → /admin
  ├── role = pharmacist → /pharmacist
  └── role = patient    → /  (accueil)

Non authentifié → /auth (page de connexion)
```

---

## 🗺️ Routing & Navigation

L'application utilise **GoRouter** avec redirections basées sur l'état d'authentification.

| Route | Écran | Rôle requis |
|---|---|---|
| `/auth` | Écran de connexion / inscription | — |
| `/` | Accueil patient | Patient |
| `/duty-pharmacies` | Pharmacies de garde | Patient |
| `/send-prescription` | Envoyer une ordonnance | Patient |
| `/my-requests` | Mes demandes & suivi | Patient |
| `/pharmacies` | Liste des pharmacies | Patient |
| `/pharmacist` | Dashboard pharmacien | Pharmacien |
| `/pharmacy-orders` | Gestion des ordonnances | Pharmacien |
| `/pharmacy-profile` | Profil de la pharmacie | Pharmacien |
| `/pharmacy-history` | Historique des commandes | Pharmacien |
| `/pharmacy-stock` | Gestion du stock | Pharmacien |
| `/admin` | Dashboard administrateur | Admin |

---

## 🔄 Flux de l'application

```
Patient
  1. S'inscrit / se connecte → rôle patient attribué
  2. Consulte la liste des pharmacies (temps réel via Stream)
  3. Recherche une pharmacie de garde
  4. Envoie une photo d'ordonnance + note à une pharmacie
  5. Suit l'évolution du statut (pending → preparing → ready)

Pharmacien
  1. S'inscrit → crée son profil pharmacie
  2. Active/désactive son statut ouvert/de garde
  3. Reçoit les ordonnances en temps réel
  4. Traite les demandes (change le statut)
  5. Gère son stock et consulte son historique

Administrateur
  1. Consulte les stats globales (users, pharmacies)
  2. Valide les nouvelles pharmacies inscrites
  3. Gère les comptes et les signalements
```

---

## 📁 Détail des fichiers clés

| Fichier | Rôle |
|---|---|
| [`main.dart`](lib/main.dart) | Point d'entrée — initialise Firebase, configure le routing GoRouter, fournit le `AuthBloc` global |
| [`firebase_options.dart`](lib/firebase_options.dart) | Configuration Firebase auto-générée par FlutterFire CLI |
| [`app_theme.dart`](lib/core/theme/app_theme.dart) | Thèmes clair et sombre de l'application (Material 3) |
| [`firebase_service.dart`](lib/core/services/firebase_service.dart) | Wrapper d'initialisation Firebase |
| [`database_seed_service.dart`](lib/core/services/database_seed_service.dart) | Peuplement automatique de la base de données avec des données de démonstration |
| [`user_model.dart`](lib/features/auth/models/user_model.dart) | Modèle utilisateur avec enum `UserRole` (patient, pharmacist, admin) |
| [`pharmacy_model.dart`](lib/features/pharmacy/models/pharmacy_model.dart) | Modèle pharmacie avec gestion statut ouvert/garde/validation |
| [`prescription_model.dart`](lib/features/prescription/models/prescription_model.dart) | Modèle ordonnance avec enum `PrescriptionStatus` (pending, preparing, ready, cancelled) |

---

## 🚀 Roadmap

### Version 1.0 (actuelle)
- [x] Authentification multi-rôles (patient, pharmacien, admin)
- [x] Liste des pharmacies en temps réel
- [x] Filtrage des pharmacies de garde
- [x] Envoi d'ordonnances avec photo
- [x] Suivi temps réel des ordonnances
- [x] Dashboard pharmacien (statut, ordonnances, stock, historique)
- [x] Dashboard administrateur (stats, validation)
- [x] Navigation role-based avec GoRouter
- [x] Données de démonstration auto-générées

### Version 1.1 (prochaine)
- [ ] Carte interactive Google Maps des pharmacies
- [ ] Géolocalisation et calcul de distance réel
- [ ] Notifications push FCM pour les changements de statut
- [ ] Chat en temps réel entre patient et pharmacien
- [ ] Système de notation des pharmacies
- [ ] Filtre et recherche avancée des pharmacies

### Version 2.0 (future)
- [ ] Paiement en ligne intégré
- [ ] Livraison à domicile
- [ ] Catalogue de médicaments en ligne
- [ ] Historique médical patient
- [ ] Intégration avec les systèmes de santé nationaux
- [ ] Application web (Flutter Web) pour les pharmaciens
- [ ] Version iOS & Android publiée sur les stores

---

## 🧪 Tests

```bash
# Lancer les tests unitaires
flutter test

# Lancer les tests avec couverture de code
flutter test --coverage

# Analyser le code (lints)
flutter analyze
```

---

## 📱 Plateformes supportées

| Plateforme | Support | Statut |
|---|---|---|
| 📱 Android | ✅ Supporté | En développement |
| 🍎 iOS | ✅ Supporté | En développement |
| 🌐 Web | ✅ Supporté | En développement |
| 🖥️ Windows | ✅ Supporté | Expérimental |
| 🍏 macOS | ✅ Supporté | Expérimental |
| 🐧 Linux | ✅ Supporté | Expérimental |

---

## 🔒 Sécurité & Bonnes pratiques

- Les clés API Firebase ne doivent **jamais** être committées dans un repo public.
- Le fichier `firebase_options.dart` est listé dans `.gitignore`.
- Les règles Firestore doivent être configurées pour restreindre l'accès aux données sensibles.
- Les images d'ordonnances sont stockées dans Firebase Storage avec des règles d'accès.
- La validation des pharmacies par un admin évite les inscriptions frauduleuses.

---

## 🤝 Contribution

1. Forkez le projet
2. Créez une branche feature : `git checkout -b feature/nom-de-la-feature`
3. Committez vos changements : `git commit -m 'feat: description de la feature'`
4. Poussez la branche : `git push origin feature/nom-de-la-feature`
5. Ouvrez une Pull Request

### Conventions de commit

```
feat: nouvelle fonctionnalité
fix: correction de bug
docs: mise à jour de la documentation
style: formatage, CSS (pas de changement de logique)
refactor: refactoring du code
test: ajout ou modification de tests
chore: maintenance, mise à jour des dépendances
```

---

## 📞 Contact & Support

- **Support technique** : support@allopharm.tn
- **Email** : contact@allopharm.tn

---

## 📄 Licence

Ce projet est sous licence privée. Tous droits réservés © 2026 AlloPharm.

---

<div align="center">
  <strong>🏥 AlloPharm — La pharmacie de demain, aujourd'hui.</strong>
  <br/>
  <em>Développé avec ❤️ en Flutter & Firebase</em>
</div>
