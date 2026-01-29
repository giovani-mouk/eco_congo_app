# ECO CONGO - Application Mobile Complète

## 🌱 Description

ECO CONGO est une application mobile Flutter complète pour la gestion des déchets à Brazzaville. Elle permet aux citoyens de signaler les dépôts sauvages, de suivre les collectes, et aux agents de gérer les opérations de manière efficace.

## 🏗️ Architecture du Projet

### Structure des Dossiers

```
lib/
├── main.dart                    # Point d'entrée avec configuration des providers
├── core/                        # Constantes et utilitaires
├── data/                        # Couche de données
│   ├── models/                  # Modèles de données (UML)
│   └── services/               # Services API
├── providers/                  # Gestion d'état (Provider)
├── screens/                     # Écrans de l'application
├── widgets/                     # Widgets réutilisables
└── shared/                      # Ressources partagées
```

### Pattern Architectural

- **Pattern**: MVVM avec Provider
- **Gestion d'état**: Provider
- **Navigation**: GoRouter
- **Architecture**: Clean Architecture avec séparation des responsabilités

## 📱 Fonctionnalités

### Pour les Citoyens
- ✅ Inscription et connexion sécurisées
- ✅ Signalement de déchets avec photo et géolocalisation
- ✅ Consultation de la carte des zones critiques
- ✅ Calendrier des collectes par quartier
- ✅ Section éducative sur le tri des déchets
- ✅ Gestion du profil utilisateur

### Pour les Agents
- ✅ Gestion des signalements
- ✅ Mise à jour des statuts
- ✅ Planification des collectes
- ✅ Notifications en temps réel

### Pour les Administrateurs
- ✅ Panneau d'administration complet
- ✅ Gestion des utilisateurs
- ✅ Statistiques et rapports
- ✅ Gestion du contenu éducatif

## 🛠️ Technologies Utilisées

### Frontend (Flutter)
- **Flutter**: 3.10.7+
- **Dart**: Langage principal
- **Provider**: Gestion d'état
- **GoRouter**: Navigation
- **Google Maps**: Cartographie
- **Camera**: Prise de photos
- **Geolocator**: Géolocalisation
- **Firebase**: Authentification et base de données

### Backend (Node.js)
- **Node.js**: Runtime JavaScript
- **Express**: Framework web
- **PostgreSQL**: Base de données
- **JWT**: Authentification
- **Docker**: Conteneurisation

## 🚀 Installation et Démarrage

### Prérequis
- Flutter SDK 3.10.7+
- Dart SDK
- Node.js 18+
- PostgreSQL 15+
- Docker et Docker Compose (recommandé)

### Installation du Frontend

1. **Cloner le projet**
```bash
git clone <repository-url>
cd eco_congo_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configurer Firebase**
   - Créer un projet Firebase
   - Ajouter le fichier `google-services.json` (Android)
   - Ajouter le fichier `GoogleService-Info.plist` (iOS)

4. **Lancer l'application**
```bash
flutter run
```

### Installation du Backend

1. **Naviguer vers le dossier backend**
```bash
cd backend
```

2. **Configurer les variables d'environnement**
```bash
cp .env.example .env
# Éditer .env avec vos configurations
```

3. **Démarrer avec Docker**
```bash
docker compose up
```

4. **Ou démarrer manuellement**
```bash
npm install
npm run dev
```

## 📊 Modèles de Données (UML)

### Entités Principales

#### Utilisateur
```dart
class Utilisateur {
  final String id;
  final String nom;
  final String email;
  final String telephone;
  final Role role;           // CITOYEN, AGENT, ADMINISTRATEUR
  final String quartier;
  final DateTime dateInscription;
  final bool estActif;
}
```

#### Signalement
```dart
class Signalement {
  final String id;
  final String idUtilisateur;
  final double latitude;
  final double longitude;
  final String description;
  final String photoUrl;
  final DateTime dateSignalement;
  final Statut statut;       // EN_ATTENTE, EN_COURS, COLLECTE, ANNULE
  final Priorite priorite;   // FAIBLE, MOYENNE, ELEVEE, URGENTE
}
```

#### Collecte
```dart
class Collecte {
  final String id;
  final String idSignalement;
  final String idAgent;
  final DateTime dateCollecte;
  final Statut statut;
  final String commentaire;
}
```

#### Contenu Éducatif
```dart
class ContenuEducatif {
  final String id;
  final String titre;
  final String description;
  final TypeContenu type;     // ARTICLE, VIDEO, INFOGRAPHIE, GUIDE
  final String imageUrl;
  final DateTime datePublication;
  final String auteur;
}
```

## 🔌 API Endpoints

### Authentification
- `POST /api/auth/register` - Inscription
- `POST /api/auth/login` - Connexion
- `GET /api/auth/me` - Informations utilisateur

### Signalements
- `GET /api/signalements` - Liste des signalements
- `POST /api/signalements` - Créer un signalement
- `PUT /api/signalements/:id/status` - Mettre à jour le statut

### Collectes
- `GET /api/collectes` - Liste des collectes
- `POST /api/collectes` - Planifier une collecte
- `PUT /api/collectes/:id` - Mettre à jour une collecte

### Éducation
- `GET /api/articles` - Liste des articles
- `POST /api/articles` - Créer un article (admin)
- `GET /api/articles/:id` - Détails d'un article

## 🎨 Interface Utilisateur

### Thème et Design
- **Design Material 3**
- **Thème clair/sombre**
- **Palette de couleurs verte (écologie)**
- **Typographie moderne et lisible**

### Écrans Principaux
1. **Splash Screen** - Écran de chargement
2. **Authentification** - Connexion/Inscription
3. **Accueil** - Tableau de bord personnel
4. **Signalement** - Formulaire de signalement
5. **Carte** - Vue cartographique des zones
6. **Agenda** - Calendrier des collectes
7. **Éducation** - Contenu éducatif
8. **Profil** - Gestion du profil
9. **Administration** - Panneau admin

## 🧪 Tests

### Tests Unitaires
```bash
flutter test
```

### Tests d'Intégration
```bash
flutter test integration_test/
```

### Tests de Performance
```bash
flutter test --performance
```

## 📦 Déploiement

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🔧 Configuration

### Variables d'Environnement

#### Backend (.env)
```env
PORT=3000
DB_HOST=localhost
DB_PORT=5432
DB_NAME=eco_congo
DB_USER=postgres
DB_PASSWORD=password
JWT_SECRET=votre_secret_jwt
JWT_EXPIRES_IN=7d
```

#### Firebase
- Activer Authentication (Email/Password)
- Configurer Firestore Database
- Configurer Firebase Storage

## 📈 Performance

### Optimisations
- ✅ Lazy loading des images
- ✅ Pagination des listes
- ✅ Cache local avec SharedPreferences
- ✅ Optimisation des rebuilds avec Provider
- ✅ Compression des images avant upload

### Métriques
- Temps de démarrage < 5 secondes
- Navigation < 1 seconde
- Upload photo < 10 secondes

## 🔒 Sécurité

### Mesures Implémentées
- ✅ JWT tokens avec expiration
- ✅ Hashage des mots de passe (bcrypt)
- ✅ Validation des entrées utilisateur
- ✅ HTTPS/TLS pour les communications
- ✅ Permissions granulaires

## 🌍 Internationalisation

### Langues Supportées
- 🇫🇷 Français (par défaut)
- 🇨🇩 Lingala (à venir)

## 📝 Journal des Modifications

### v1.0.0 (26/01/2026)
- ✅ Version initiale complète
- ✅ Fonctionnalités de base implémentées
- ✅ Architecture MVVM avec Provider
- ✅ Backend Node.js + PostgreSQL
- ✅ Tests unitaires

### Améliorations Futures
- 🔄 Mode hors ligne
- 🔄 Notifications push avancées
- 🔄 Statistiques détaillées
- 🔄 Multilingue complet
- 🔄 Intégration paiement

## 👥 Équipe de Développement

- **Architecture Logicielle**: Senior Developer
- **Développement Flutter**: Expert Flutter
- **Backend**: Node.js Developer
- **Base de Données**: PostgreSQL DBA
- **Tests**: QA Engineer

## 📞 Support

### Documentation Technique
- [UML Diagrams](./UML_DIAGRAMS.md)
- [Cahier des Charges](./CAHIER_DES_CHARGES.md)
- [Guide Backend](./backend/README.md)

### Contact
- Email: support@eco-congo.cd
- Téléphone: +242 XX XX XX XX

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

---

**ECO CONGO** - Ensemble pour un Brazzaville propre! 🌱♻️
