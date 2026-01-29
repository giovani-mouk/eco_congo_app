# Cahier des Charges Fonctionnel - ECO CONGO

## 1. Introduction

### 1.1 Objectif du document
Ce cahier des charges fonctionnel décrit les spécifications détaillées de l'application mobile ECO CONGO, une solution de gestion des déchets pour la ville de Brazzaville.

### 1.2 Périmètre de l'application
L'application permet aux citoyens de signaler des déchets, de suivre les collectes, de s'éduquer sur les bonnes pratiques et aux agents de gérer les opérations de collecte.

### 1.3 Acteurs identifiés
- **Citoyen** : Utilisateur standard qui signale les déchets
- **Agent de collecte** : Gère les signalements et les collectes
- **Administrateur** : Supervise l'ensemble du système

## 2. Cas d'utilisation détaillés

### 2.1 CU-01: Gestion du compte utilisateur

#### 2.1.1 Scénario nominal - Inscription
**Acteur** : Citoyen
**Préconditions** : L'utilisateur a l'application installée et une connexion internet

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur lance l'application | Écran d'accueil s'affiche |
| 2 | L'utilisateur clique sur "S'inscrire" | Formulaire d'inscription s'affiche |
| 3 | L'utilisateur remplit tous les champs obligatoires | Formulaire validé côté client |
| 4 | L'utilisateur soumet le formulaire | Vérification des données |
| 5 | Système crée le compte utilisateur | Compte créé avec succès |
| 6 | Système envoie email de confirmation | Email reçu par l'utilisateur |
| 7 | Redirection vers l'écran d'accueil | Message "Inscription réussie" affiché |

#### 2.1.2 Scénarios d'exception - Inscription

**Exception 1: Email déjà existant**
- Étape 5: Système détecte email déjà utilisé
- Résultat: Message "Cet email est déjà utilisé" affiché
- Retour: Étape 3 avec conservation des autres données

**Exception 2: Format email invalide**
- Étape 3: Validation côté client échoue
- Résultat: Champ email surligné en rouge avec message "Format invalide"
- Retour: Étape 3

**Exception 3: Mot de passe trop court**
- Étape 3: Validation mot de passe échoue (min 8 caractères)
- Résultat: Message "Le mot de passe doit contenir au moins 8 caractères"
- Retour: Étape 3

**Exception 4: Connexion internet indisponible**
- Étape 5: Pas de connexion réseau
- Résultat: Message "Vérifiez votre connexion internet"
- Retour: Étape 3

#### 2.1.3 Scénario nominal - Connexion
**Acteur** : Citoyen
**Préconditions** : L'utilisateur possède un compte valide

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur lance l'application | Écran de connexion s'affiche |
| 2 | L'utilisateur saisit email et mot de passe | Champs remplis |
| 3 | L'utilisateur clique sur "Se connecter" | Vérification des identifiants |
| 4 | Système valide les identifiants | Authentification réussie |
| 5 | Redirection vers le tableau de bord | Accès à l'application |

#### 2.1.4 Scénarios d'exception - Connexion

**Exception 1: Identifiants incorrects**
- Étape 4: Email ou mot de passe incorrect
- Résultat: Message "Email ou mot de passe incorrect"
- Retour: Étape 2

**Exception 2: Compte non vérifié**
- Étape 4: Email non confirmé
- Résultat: Message "Veuillez vérifier votre email"
- Retour: Étape 2

**Exception 3: Trop de tentatives échouées**
- Étape 4: Plus de 5 tentatives échouées
- Résultat: Compte temporairement bloqué (15 minutes)
- Message: "Trop de tentatives. Réessayez dans 15 minutes"

### 2.2 CU-02: Signalement de déchets

#### 2.2.1 Scénario nominal - Signalement
**Acteur** : Citoyen
**Préconditions** : Utilisateur connecté, GPS activé

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur clique sur "Signaler un déchet" | Écran de signalement s'ouvre |
| 2 | L'utilisateur prend une photo du déchet | Photo capturée et affichée |
| 3 | Système détecte automatiquement la position | Coordonnées GPS obtenues |
| 4 | L'utilisateur ajoute une description | Texte saisi |
| 5 | L'utilisateur sélectionne la priorité | Priorité choisie (Faible/Moyenne/Élevée/Urgente) |
| 6 | L'utilisateur soumet le signalement | Signalement enregistré |
| 7 | Confirmation affichée | "Signalement envoyé avec succès" |
| 8 | Notification envoyée aux agents concernés | Agents notifiés |

#### 2.2.2 Scénarios d'exception - Signalement

**Exception 1: GPS désactivé**
- Étape 3: GPS non disponible
- Résultat: Message "Veuillez activer votre GPS"
- Option: Saisie manuelle de l'adresse

**Exception 2: Photo non prise**
- Étape 2: L'utilisateur saute l'étape photo
- Résultat: Message "Une photo est obligatoire"
- Retour: Étape 2

**Exception 3: Description trop courte**
- Étape 4: Moins de 10 caractères
- Résultat: Message "Description trop courte (min 10 caractères)"
- Retour: Étape 4

**Exception 4: Taille photo trop grande**
- Étape 2: Photo > 5MB
- Résultat: Compression automatique ou message "Photo trop volumineuse"
- Option: Choisir une autre photo

**Exception 5: Hors zone de couverture**
- Étape 3: Position hors de Brazzaville
- Résultat: Message "Ce signalement est hors de notre zone d'intervention"
- Retour: Étape 3

### 2.3 CU-03: Consultation de la carte

#### 2.3.1 Scénario nominal - Consultation
**Acteur** : Citoyen/Agent
**Préconditions** : Utilisateur connecté

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur clique sur "Carte des zones" | Carte interactive s'affiche |
| 2 | Système charge les signalements actifs | Marqueurs affichés sur la carte |
| 3 | L'utilisateur peut zoomer/dézoomer | Navigation fluide sur la carte |
| 4 | L'utilisateur clique sur un marqueur | Détails du signalement s'affichent |
| 5 | L'utilisateur peut filtrer par priorité | Filtre appliqué dynamiquement |

#### 2.3.2 Scénarios d'exception - Carte

**Exception 1: Connexion internet faible**
- Étape 2: Chargement lent des données
- Résultat: Message "Chargement en cours..." avec indicateur
- Fallback: Affichage des données en cache si disponible

**Exception 2: Permission de localisation refusée**
- Étape 1: Localisation non autorisée
- Résultat: Message "Activez la localisation pour une meilleure expérience"
- Option: Continuer sans localisation

**Exception 3: Service de carte indisponible**
- Étape 1: Service Google Maps hors service
- Résultat: Message "Service de carte temporairement indisponible"
- Fallback: Affichage de la liste des signalements

### 2.4 CU-04: Gestion du calendrier de collecte

#### 2.4.1 Scénario nominal - Consultation
**Acteur** : Citoyen
**Préconditions** : Utilisateur connecté

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur clique sur "Calendrier collecte" | Calendrier mensuel s'affiche |
| 2 | Système affiche les dates de collecte | Jours colorés selon le quartier |
| 3 | L'utilisateur sélectionne son quartier | Filtrage par quartier |
| 4 | L'utilisateur clique sur une date | Détails de la collecte s'affichent |
| 5 | Système propose de définir un rappel | Option de rappel activable |

#### 2.4.2 Scénarios d'exception - Calendrier

**Exception 1: Quartier non trouvé**
- Étape 3: Quartier non dans la base de données
- Résultat: Message "Quartier non trouvé. Contactez le support"
- Option: Sélectionner un quartier proche

**Exception 2: Aucune collecte programmée**
- Étape 2: Pas de collecte pour le mois en cours
- Résultat: Message "Aucune collecte programmée ce mois-ci"
- Option: Consulter le mois suivant

**Exception 3: Rappel échoué**
- Étape 5: Permission notification refusée
- Résultat: Message "Activez les notifications pour les rappels"
- Option: Continuer sans rappel

### 2.5 CU-05: Section éducative

#### 2.5.1 Scénario nominal - Consultation
**Acteur** : Citoyen
**Préconditions** : Utilisateur connecté

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur clique sur "Éducation" | Page d'éducation s'affiche |
| 2 | Système affiche les catégories d'articles | Catégories visibles |
| 3 | L'utilisateur sélectionne une catégorie | Articles de la catégorie s'affichent |
| 4 | L'utilisateur clique sur un article | Contenu détaillé s'affiche |
| 5 | L'utilisateur peut partager l'article | Options de partage disponibles |

#### 2.5.2 Scénarios d'exception - Éducation

**Exception 1: Contenu non disponible**
- Étape 3: Aucun article dans la catégorie
- Résultat: Message "Aucun article disponible dans cette catégorie"
- Option: Explorer d'autres catégories

**Exception 2: Chargement échoué**
- Étape 2: Erreur de chargement du contenu
- Résultat: Message "Erreur de chargement. Réessayez plus tard"
- Option: Bouton "Réessayer"

### 2.6 CU-06: Gestion du profil utilisateur

#### 2.6.1 Scénario nominal - Modification
**Acteur** : Citoyen
**Préconditions** : Utilisateur connecté

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur accède à son profil | Informations actuelles affichées |
| 2 | L'utilisateur clique sur "Modifier" | Formulaire de modification s'affiche |
| 3 | L'utilisateur modifie les champs souhaités | Changements saisis |
| 4 | L'utilisateur sauvegarde les modifications | Mise à jour en base de données |
| 5 | Confirmation affichée | "Profil mis à jour avec succès" |

#### 2.6.2 Scénarios d'exception - Profil

**Exception 1: Email déjà utilisé**
- Étape 4: Nouvel email existe déjà
- Résultat: Message "Cet email est déjà utilisé"
- Retour: Étape 3

**Exception 2: Format invalide**
- Étape 3: Validation échoue
- Résultat: Champs concernés surlignés avec messages d'erreur
- Retour: Étape 3

### 2.7 CU-07: Gestion des notifications

#### 2.7.1 Scénario nominal - Réception
**Acteur** : Citoyen/Agent
**Préconditions** : Notifications activées

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | Système détecte un événement | Déclenchement d'une notification |
| 2 | Notification push envoyée | Notification reçue sur l'appareil |
| 3 | L'utilisateur clique sur la notification | Redirection vers l'écran concerné |
| 4 | Notification marquée comme lue | Statut mis à jour |

#### 2.7.2 Scénarios d'exception - Notifications

**Exception 1: Notifications désactivées**
- Étape 2: Permission refusée
- Résultat: Message dans l'application "Activez les notifications"
- Option: Paramètres de l'appareil

**Exception 2: Mode avion activé**
- Étape 2: Pas de connexion réseau
- Résultat: Notification enregistrée pour envoi ultérieur
- File d'attente de notifications

### 2.8 CU-08: Déconnexion

#### 2.8.1 Scénario nominal - Déconnexion
**Acteur** : Tous utilisateurs
**Préconditions** : Utilisateur connecté

| Étape | Action | Résultat attendu |
|-------|--------|------------------|
| 1 | L'utilisateur clique sur "Déconnexion" | Confirmation demandée |
| 2 | L'utilisateur confirme la déconnexion | Session terminée |
| 3 | Redirection vers l'écran de connexion | Écran de connexion affiché |
| 4 | Données locales sécurisées | Cache nettoyé |

#### 2.8.2 Scénarios d'exception - Déconnexion

**Exception 1: Annulation**
- Étape 2: L'utilisateur annule
- Résultat: Retour à l'écran précédent
- Session maintenue

**Exception 2: Erreur réseau**
- Étape 2: Pas de connexion pour invalider le token
- Résultat: Déconnexion locale uniquement
- Message "Déconnexion locale. Token invalidé au prochain démarrage"

## 3. Exigences non fonctionnelles

### 3.1 Performance
- Temps de réponse < 3 secondes pour 95% des requêtes
- Démarrage de l'application < 5 secondes
- Support de 1000 utilisateurs simultanés

### 3.2 Sécurité
- Chiffrement des communications (HTTPS/TLS)
- Hashage des mots de passe (bcrypt)
- Token d'authentification JWT avec expiration
- Validation des entrées utilisateur

### 3.3 Disponibilité
- Taux de disponibilité > 99%
- Sauvegarde quotidienne des données
- Plan de reprise d'activité

### 3.4 Ergonomie
- Interface intuitive et responsive
- Accessibilité WCAG 2.1 niveau AA
- Support des langues français et lingala

## 4. Contraintes techniques

### 4.1 Plateformes supportées
- Android 8.0+ (API 26+)
- iOS 12.0+
- Web (navigateurs modernes)

### 4.2 Technologies
- Framework: Flutter
- Base de données: PostgreSQL
- API: RESTful
- Cartographie: Google Maps API
- Notifications: Firebase Cloud Messaging

## 5. Validation et tests

### 5.1 Tests d'acceptation
- Chaque scénario nominal testé avec succès
- Tous les scénarios d'exception couverts
- Tests de charge et de performance
- Tests de sécurité (OWASP)

### 5.2 Critères de validation
- 100% des cas d'utilisation fonctionnels
- 0 bug critique en production
- Score d'accessibilité > 90%
- Satisfaction utilisateur > 4/5

---

**Version**: 1.0
**Date**: 26 janvier 2026
**Auteur**: Équipe de développement ECO CONGO
