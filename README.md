# 🌍 ECO CONGO - Application Mobile de Gestion des Déchets

## 📱 Description

ECO CONGO est une application mobile innovante conçue pour transformer la gestion des déchets à Brazzaville. Elle permet aux citoyens de signaler les dépôts sauvages, de consulter les calendriers de collecte et d'accéder à du contenu éducatif sur les bonnes pratiques environnementales.

## ✨ Fonctionnalités Principales

### 🏠 Pour les Citoyens
- **Signalement de déchets** : Prenez une photo, localisez automatiquement et décrivez le problème
- **Carte interactive** : Visualisez tous les signalements en temps réel sur la carte de Brazzaville
- **Calendrier de collecte** : Consultez les jours de passage des agents de collecte dans votre quartier
- **Section éducative** : Apprenez les bonnes pratiques de gestion des déchets
- **Notifications** : Recevez des alertes en temps réel sur les collectes et les mises à jour

### 🚛 Pour les Agents de Collecte
- **Gestion des signalements** : Consultez et traitez les signalements assignés
- **Mise à jour des statuts** : Suivez l'évolution des collectes en temps réel
- **Itinéraires optimisés** : Planifiez vos routes de collecte efficacement

### 🛡️ Pour les Administrateurs
- **Gestion des utilisateurs** : Administrez les comptes et les permissions
- **Configuration système** : Personnalisez les paramètres de l'application
- **Rapports et statistiques** : Analysez les données de performance
- **Notifications globales** : Envoyez des messages à tous les utilisateurs

## 🏗️ Architecture Technique

### Frontend (Flutter)
- **Framework** : Flutter 3.38.7
- **Navigation** : go_router
- **Architecture** : MVVM avec Providers
- **Thème** : Mode clair/sombre dynamique
- **Localisation** : Support multilingue

### Backend (Node.js)
- **Runtime** : Node.js 18+
- **Framework** : Express.js
- **Base de données** : PostgreSQL 14+
- **Authentification** : JWT
- **API** : RESTful

## 📋 Prérequis

### Pour le développement
- Flutter SDK 3.38.7+
- Node.js 18+
- PostgreSQL 14+
- Git

### Pour l'utilisation
- Android 8.0+ ou iOS 12+
- Connexion internet
- GPS activé
- Caméra

## 🚀 Installation

### 1. Cloner le dépôt
```bash
git clone https://github.com/[VOTRE_USERNAME]/eco_congo_app.git
cd eco_congo_app
```

### 2. Installer les dépendances Flutter
```bash
flutter pub get
```

### 3. Configurer le backend
```bash
cd backend
npm install
cp .env.example .env
# Configurer .env avec vos informations
```

### 4. Lancer l'application
```bash
# Frontend
flutter run

# Backend
cd backend
npm start
```

## 📱 Build pour Android

### APK Debug
```bash
flutter build apk --debug
```

### APK Release
```bash
flutter build apk --release
```

### Installation sur téléphone
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

## 📊 Documentation

- [Cahier des charges](./CAHIER_DES_CHARGES.md) - Spécifications fonctionnelles détaillées
- [Diagrammes UML](./UML_DIAGRAMS.md) - Architecture système complète
- [Guide Backend](./BACKEND_GUIDE.md) - Implémentation du backend
- [Relations UML](./UML_RELATIONS.md) - Relations entre classes détaillées

## 🎯 Cas d'utilisation

### CU-01: Gestion du compte
- Inscription et authentification des utilisateurs
- Gestion du profil personnel

### CU-02: Signalement de déchets
- Capture photo et localisation GPS
- Description et priorisation des problèmes

### CU-03: Consultation de la carte
- Visualisation interactive des signalements
- Filtrage par statut et priorité

### CU-04: Gestion du calendrier
- Planning des collectes par quartier
- Mises à jour en temps réel

### CU-05: Section éducative
- Articles et guides sur le recyclage
- Partage et favoris

## 🤝 Contribuer

1. Fork le projet
2. Créer une branche (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commiter les changements (`git commit -m 'Ajouter nouvelle fonctionnalité'`)
4. Pusher vers la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Ouvrir une Pull Request

## 📝 License

Ce projet est sous license MIT - voir le fichier [LICENSE](LICENSE) pour plus de détails.

## 📞 Contact

- **Projet** : ECO CONGO
- **Email** : ecocongo@example.com
- **Localisation** : Brazzaville, République du Congo

## 🙏 Remerciements

Merci à tous les contributeurs qui participent à rendre Brazzaville plus propre et plus verte !

---

**🌱 Ensemble pour une ville plus propre !**
