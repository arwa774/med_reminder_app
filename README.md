# 💊 MedReminder — Application Flutter de Rappel Intelligent de Médicaments

> Mini Projet — Module Développement Mobile Cross-Plateforme | DS 2026

---

## Description du Projet

**MedReminder** est une application mobile cross-plateforme développée avec Flutter qui permet aux patients de gérer leurs médicaments de manière intelligente. L'application combine la gestion des rappels avec une détection automatique des interactions médicamenteuses dangereuses, expliquées en langage simple grâce à l'Intelligence Artificielle (Google Gemini).

### Problème résolu
Un patient qui prend plusieurs médicaments simultanément risque des interactions dangereuses. Par exemple, prendre **Warfarin** (anticoagulant) avec **Ibuprofen** (anti-inflammatoire) peut provoquer des hémorragies internes graves. MedReminder détecte ces dangers automatiquement et les explique clairement.

---

## Fonctionnalités Principales

| Fonctionnalité | Description |
|---|---|
| Authentification | Email/Password + Google SSO (Firebase Auth) |
| Gestion médicaments | Ajouter, lister, supprimer des médicaments |
| Détection interactions | Vérification automatique des conflits médicamenteux |
| Explication IA | Explication en français simple via Google Gemini |
| Rappels intelligents | Notifications à l'heure de prise du médicament |
| Dashboard | Graphiques d'adhérence avec fl_chart |
| Multilingue | Support Français et Anglais |
| JWT Token | Authentification sécurisée par token |
| Persistance locale | Stockage offline avec SharedPreferences |
| Persistance cloud | Synchronisation temps réel avec Firestore |

---

## Architecture du Projet

Le projet suit la **Clean Architecture** divisée en 3 couches distinctes :

```
┌─────────────────────────────────────────┐
│         PRESENTATION LAYER              │
│   (Widgets Flutter + Riverpod)          │
├─────────────────────────────────────────┤
│           DOMAIN LAYER                  │
│   (Use Cases + Entities + Interfaces)   │
├─────────────────────────────────────────┤
│            DATA LAYER                   │
│   (Repositories + APIs + Firebase)      │
└─────────────────────────────────────────┘
```

### Pourquoi Clean Architecture ?
- **Séparation des responsabilités** : l'UI ne connaît pas la base de données
- **Testabilité** : chaque couche est testable indépendamment
- **Maintenabilité** : modifier une couche n'impacte pas les autres

---

## Structure des Dossiers

```
lib/
├── core/                          # Code partagé global
│   ├── constants/                 # Couleurs, strings, endpoints API
│   ├── errors/                    # Gestion des exceptions
│   ├── local/                     # Service de stockage local
│   │   └── local_storage_service.dart
│   ├── network/                   # Configuration Dio (HTTP)
│   ├── router/                    # Navigation go_router
│   │   └── app_router.dart
│   └── theme/                     # Thème Material Design
│       └── app_theme.dart
│
├── features/                      # Fonctionnalités de l'app
│   ├── auth/                      # Module authentification
│   │   ├── data/                  # Implémentation Firebase Auth
│   │   ├── domain/                # Interface repository auth
│   │   └── presentation/          # Écrans login/register + providers
│   │       ├── auth_provider.dart
│   │       ├── login_screen.dart
│   │       ├── register_screen.dart
│   │       └── profile_screen.dart
│   │
│   ├── medications/               # Module médicaments
│   │   ├── data/                  # Repository Firestore + SharedPreferences
│   │   │   └── medication_repository.dart
│   │   ├── domain/                # Entité médicament
│   │   └── presentation/          # Écrans + providers Riverpod
│   │       ├── medication_provider.dart
│   │       ├── medication_list_screen.dart
│   │       └── add_medication_screen.dart
│   │
│   ├── interactions/              # Module détection interactions
│   │   ├── data/                  # Service RxNorm + Gemini API
│   │   │   └── interaction_service.dart
│   │   └── presentation/          # Écran résultats
│   │       └── interaction_screen.dart
│   │
│   ├── reminders/                 # Module rappels
│   │   └── data/
│   │       └── reminder_service.dart
│   │
│   └── dashboard/                 # Module tableau de bord
│       └── presentation/
│           └── dashboard_screen.dart
│
├── models/                        # Modèles de données partagés
│   └── medication.dart
│
└── widgets/                       # Widgets réutilisables
```

---

## Technologies Utilisées

### Frontend
| Package | Version | Utilisation |
|---|---|---|
| Flutter | 3.x | Framework UI cross-platform |
| flutter_riverpod | ^2.5.1 | State Management |
| go_router | ^13.2.0 | Navigation déclarative |
| fl_chart | ^0.67.0 | Graphiques et visualisations |

### Backend & APIs
| Service | Type | Utilisation |
|---|---|---|
| Firebase Auth | Authentification | Login email/password + Google SSO |
| Cloud Firestore | Base de données cloud | Stockage médicaments et historique |
| Google Gemini API | LLM gratuit | Explication IA des interactions |
| RxNorm API (NIH) | API médicale publique | Base de données interactions médicamenteuses |

### Stockage
| Package | Type | Utilisation |
|---|---|---|
| shared_preferences | Local | Cache médicaments offline |
| cloud_firestore | Cloud | Synchronisation temps réel |

---

## Intelligence Artificielle — Pipeline de Détection

Le cœur intelligent de l'application fonctionne en 2 étapes :

```
Étape 1 — DÉTECTION
Base de données locale des interactions connues
(Warfarin + Ibuprofen = interaction HIGH severity)
           ↓
Étape 2 — EXPLICATION (Google Gemini API)
"Un patient prend Warfarin et Ibuprofen ensemble.
 Explique en français simple pourquoi c'est dangereux..."
           ↓
Résultat affiché à l'utilisateur avec badge de sévérité
🔴 Élevée / 🟠 Modérée / 🟡 Faible
```

### Pourquoi Gemini et pas ChatGPT ?
Google Gemini offre une **API gratuite** (gemini-1.5-flash) contrairement à OpenAI qui nécessite une carte bancaire. Pour un projet étudiant, c'est la solution optimale.

---

## State Management — Riverpod

L'application utilise **Riverpod** avec le système de génération de code (`@riverpod`).

### Types de Providers utilisés

#### 1. AsyncNotifierProvider
Pour les opérations asynchrones (API, base de données) :
```dart
@riverpod
class MedicationNotifier extends _$MedicationNotifier {
  @override
  Future<List<Medication>> build() async {
    // Chargement initial des médicaments
  }
  
  Future<void> addMedication(Medication med) async {
    state = const AsyncValue.loading(); // Loading spinner
    state = await AsyncValue.guard(() async {
      // Sauvegarde + rechargement
    });
  }
}
```

#### 2. StateProvider
Pour les états simples (langue, navigation) :
```dart
final languageProvider = StateProvider<Locale>((ref) => const Locale('fr'));
```

#### 3. Provider (injection de dépendances)
```dart
@riverpod
MedicationRepository medicationRepository(MedicationRepositoryRef ref) {
  return MedicationRepository();
}
```

### Pourquoi Riverpod ?
- **Pas de BuildContext nécessaire** : accès aux données depuis n'importe où
- **Gestion automatique du loading/error/data** avec `AsyncValue`
- **Immutabilité** : évite les bugs d'état incohérent

---

## Stratégie de Persistance — Offline First

L'application suit le pattern **"Offline First"** :

```
Utilisateur ajoute un médicament
         ↓
1. Sauvegarde immédiate dans SharedPreferences (LOCAL)
         ↓
2. Synchronisation avec Firestore (CLOUD)
         ↓
Au prochain démarrage :
- Si internet disponible → sync depuis Firestore
- Si pas internet → affiche depuis SharedPreferences
```

**Justification** : Un patient qui prend ses médicaments le matin ne doit pas être bloqué par une coupure internet.

---

##  Authentification & Sécurité — JWT

### Firebase JWT Token
Firebase Auth utilise les **JSON Web Tokens (JWT)** pour sécuriser chaque requête :

```
1. L'utilisateur se connecte avec email/password
2. Firebase génère un JWT Token (valide 1 heure)
3. Ce token est envoyé dans chaque requête Firestore
4. Firestore vérifie le token → autorise ou refuse l'accès
```

### Structure d'un JWT Token
```
Header.Payload.Signature
eyJhbGciOiJSUzI1NiJ9.eyJ1c2VySWQiOiJ4eHh4In0.SIGNATURE
```

Le token contient : l'UID utilisateur, l'email, la date d'expiration.

### Google SSO
L'authentification Google utilise le protocole **OAuth 2.0** :
1. L'utilisateur clique "Continuer avec Google"
2. Popup Google s'ouvre
3. L'utilisateur accepte les permissions
4. Google renvoie un `idToken` et `accessToken`
5. Firebase valide ces tokens et crée une session

---

## Visualisation de Données — fl_chart

Le Dashboard affiche :
- **BarChart** : nombre de prises par médicament
- **StatCards** : total médicaments, prises/jour, actifs

### Données affichées
Les données proviennent directement de Firestore via le `MedicationNotifier` Riverpod — pas de données fictives.

---

## Système de Rappels

Le `ReminderService` fonctionne avec un **Timer** qui vérifie chaque minute :

```dart
Timer.periodic(Duration(minutes: 1), (_) => _check())
```

À chaque vérification :
1. Récupère l'heure actuelle (format HH:MM)
2. Compare avec les horaires de chaque médicament
3. Si correspondance → affiche une bannière verte avec SnackBar

**Note** : Ce système fonctionne tant que l'app est ouverte. Pour les notifications en arrière-plan, `flutter_local_notifications` est inclus dans les dépendances pour une implémentation future sur Android.

---

## Multilingue — Internationalisation

L'application supporte **Français et Anglais** via :
- `flutter_localizations` pour les composants Material
- `StateProvider<Locale>` Riverpod pour le changement dynamique
- Textes traduits directement dans les widgets

```dart
final locale = ref.watch(languageProvider);
Text(locale.languageCode == 'fr' ? 'Médicaments' : 'Medications')
```

---

## Installation & Lancement

### Prérequis
- Flutter SDK 3.x
- Dart SDK 3.x
- Node.js (pour Firebase CLI)
- Android Studio (pour émulateur)

### Étapes

```bash
# 1. Cloner le projet
git clone https://github.com/votre-username/med_reminder

# 2. Installer les dépendances
flutter pub get

# 3. Générer le code Riverpod
dart run build_runner build --delete-conflicting-outputs

# 4. Lancer l'application
flutter run -d chrome --web-browser-flag "--disable-web-security"
# ou sur Android :
flutter run -d android
```

---

## 🎬 Script de Démonstration

### Scénario de démo recommandé (5 minutes)

**1. Authentification (1 min)**
- Montrer l'écran de login
- Se connecter avec email/password
- Montrer le bouton Google SSO

**2. Gestion médicaments (1 min)**
- Ajouter **Warfarin** (1000mg, une fois/jour, 08:00)
- Ajouter **Ibuprofen** (500mg, trois fois/jour, 08:00)
- Montrer la liste avec les horaires colorés

**3. Détection IA (2 min)**
- Cliquer sur l'icône 🧬 (interactions)
- Montrer le badge rouge "Sévérité : Élevée"
- Lire l'explication Gemini en français
- Expliquer le pipeline : Base locale → Gemini API

**4. Dashboard (30 sec)**
- Naviguer vers le dashboard
- Montrer le graphique en barres
- Montrer les 3 cartes de statistiques

**5. Profil & JWT (30 sec)**
- Aller sur l'écran profil
- Cliquer "Afficher JWT Token"
- Expliquer brièvement ce qu'est un JWT

**6. Rappel (30 sec)**
- Expliquer le système de rappel
- Montrer qu'un médicament à 08:00 déclenchera une bannière

**7. Multilingue (15 sec)**
- Cliquer le drapeau 🇫🇷 → passe en 🇬🇧
- Montrer que les textes changent

---

