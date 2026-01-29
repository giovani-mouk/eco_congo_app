# ECO CONGO - DIAGRAMMES UML

## 1. DIAGRAMME DE CAS D'UTILISATION

```

+---------------------+       +---------------------+       +---------------------+
|      CITOYEN        |       |   AGENT COLLECTE    |       |    ADMINISTRATEUR   |
+---------------------+       +---------------------+       +---------------------+
|                     |       |                     |       |                     |
| > Signaler déchet   |       | > Consulter signaux  |       | > Gérer utilisateurs|
| > Prendre photo     |       | > Marquer collecté  |       | > Voir statistiques |
| > Voir carte        |       | > Mettre à jour statut|      | > Configurer système|
| > Consulter agenda  |       | > Voir itinéraire   |       | > Envoyer notifs    |
| > Voir éducation    |       |                     |       | > Générer rapports  |
| > Gérer profil      |       |                     |       |                     |
|                     |       |                     |       |                     |
+----------+----------+       +----------+----------+       +----------+----------+
           |                             |                             |
           +--------------+--------------+--------------+--------------+
                          |                             |
                          v                             v
               +-----------------------------------------------+
               |            SYSTEME ECO CONGO                 |
               |                                               |
               | > Gestion des signalements                   |
               | > Géolocalisation                            |
               | > Cartographie interactive                   |
               | > Calendrier de collecte                     |
               | > Contenu éducatif                           |
               | > Notifications                              |
               | > Administration                            |
               +-----------------------------------------------+
```

## 2. DIAGRAMME DE CLASSES

```
                    +-------------------+
                    |   ADMINISTRATEUR  |
                    +-------------------+
                    | - id: String      |
                    | - idUtilisateur:  |
                    |   String          |
                    | - niveauAcces:    |
                    |   NiveauAcces     |
                    | - dateCreation:   |
                    |   DateTime        |
                    |                   |
                    | + gererUtilisateurs()|
                    | + configurerSysteme()|
                    | + genererRapports()|
                    | + envoyerNotifGlobale()|
                    | + modererContenu()|
                    +---------+---------+
                              |
                              | 1
                              v
+-------------------+        1..*        +-------------------+
|    UTILISATEUR    |<------------------|   SIGNALEMENT     |
+-------------------+                   +-------------------+
| - id: String      |                   | - id: String      |
| - nom: String     |                   | - idUtilisateur:  |
| - email: String   |                   |   String          |
| - telephone: String|                  | - idAgent: String |
| - role: Role      |                  | - latitude: double|
| - quartier: String|                  | - longitude: double|
| - dateInscription:|                  | - description:    |
|   DateTime        |                  |   String          |
| - estActif: bool  |                  | - photoUrl: String|
|                   |                  | - dateSignalement:|
| + s'inscrire()    |                  |   DateTime        |
| + seConnecter()   |                  | - statut: Statut  |
| + seDeconnecter() |                  | - priorite: Priorite|
| + modifierProfil()|                  |                   |
| + signalerDechet()|                  | + creerSignalement()|
| + consulterCarte()|                  | + ajouterPhoto()   |
| + voirAgenda()    |                  | + localiser()      |
+---------+---------+                  | + envoyerSignalement()|
          |                                        |
          | 1                                      | 1..*
          v                                        v
+-------------------+        1..*        +-------------------+
|    LOCALISATION   |<------------------|      COLLECTE      |
+-------------------+                   +-------------------+
| - id: String      |                   | - id: String      |
| - latitude: double|                   | - idSignalement:  |
| - longitude: double|                  |   String          |
| - adresse: String |                   | - idAgent: String |
| - quartier: String|                   | - dateCollecte:   |
| - ville: String   |                   |   DateTime        |
| - pays: String    |                   | - statut: Statut  |
|                   |                   | - commentaire:   |
| + obtenirCoord()  |                   |   String          |
| + calculerDistance|                  |                   |
| + formaterAdresse()|                  | + planifierCollecte()|
| + validerZone()   |                   | + marquerComplete()|
+---------+---------+                   | + notifierCitoyen()|
          |                                        |
          | 1..*                                   |
          v                                        |
+-------------------+                               |
| CONTENUEDUCATIF   |                               |
+-------------------+                               |
| - id: String      |                               |
| - titre: String   |                               |
| - description:    |                               |
|   String          |                               |
| - type: TypeContenu|                              |
| - imageUrl: String|                               |
| - datePublication:|                               |
|   DateTime        |                               |
| - auteur: String  |                               |
|                   |                               |
| + afficherArticle()|                              |
| + rechercherParType()|                             |
| + marquerCommeLu()|                               |
| + partager()      |                               |
+-------------------+                               |
                                                   |
+-------------------+        1..*        +---------+--------+
|   NOTIFICATION    |<------------------|   AGENT COLLECTE |
+-------------------+                   +-------------------+
| - id: String      |                   | - id: String      |
| - idUtilisateur:  |                   | - idUtilisateur:  |
|   String          |                   |   String          |
| - titre: String   |                   | - matricule: String|
| - message: String |                   | - zone: String    |
| - dateEnvoi:      |                   | - statut: Statut  |
|   DateTime        |                   | - dateDisponibilite:|
| - type: TypeNotif |                   |   DateTime        |
| - estLu: bool     |                   |                   |
|                   |                   | + accepterCollecte()|
| + envoyerNotif()  |                   | + mettreAJourStatut()|
| + marquerCommeLu()|                   | + voirItinéraire() |
| + archiver()      |                   | + genererRapport()|
+-------------------+                   +-------------------+

## RELATIONS UML COMPLÈTES

### 1. RELATIONS D'HÉRITAGE (---|>)
```
ADMINISTRATEUR ---|> UTILISATEUR
AGENT COLLECTE ---|> UTILISATEUR
CITOYEN ---|> UTILISATEUR
```
**Signification** : L'administrateur, l'agent et le citoyen sont des types spécialisés d'utilisateur.

### 2. RELATIONS D'ASSOCIATION SIMPLE (---)
```
UTILISATEUR --- (1..*) ---> (1) SIGNALEMENT : "crée"
AGENT COLLECTE --- (1..*) ---> (1) SIGNALEMENT : "traite"
AGENT COLLECTE --- (1..*) ---> (1..*) COLLECTE : "gère"
UTILISATEUR --- (1) ---> (1..*) NOTIFICATION : "reçoit"
AGENT COLLECTE --- (1) ---> (1..*) NOTIFICATION : "envoie"
```

### 3. RELATIONS D'AGRÉGATION (---◇)
```
SIGNALEMENT ---◇ LOCALISATION : "a"
COLLECTE ---◇ SIGNALEMENT : "concerne"
COLLECTE ---◇ LOCALISATION : "a lieu à"
```
**Signification** : La localisation peut exister indépendamment du signalement/collecte.

### 4. RELATIONS DE COMPOSITION (---◆)
```
UTILISATEUR ---◆ PROFIL_UTILISATEUR : "possède"
SIGNALEMENT ---◆ PHOTO : "contient"
ARTICLE ---◆ CONTENU_EDUCATIF : "inclut"
```
**Signification** : Le profil/photo/contenu ne peuvent exister sans leur parent.

### 5. RELATIONS DE DÉPENDANCE (..->)
```
SIGNALEMENT ..-> SERVICE_NOTIFICATION : "dépend de"
COLLECTE ..-> SERVICE_GEOLOCALISATION : "utilise"
UTILISATEUR ..-> SERVICE_AUTHENTIFICATION : "requiert"
```
**Signification** : Relation temporaire d'utilisation d'un service.

## DÉTAIL DES ASSOCIATIONS ENTRE CLASSES

### Associations Principales
1. **UTILISATEUR --- (1) ---> (1..*) SIGNALEMENT** : "crée"
   - Un utilisateur crée plusieurs signalements
   - Cardinalité : 1 vers plusieurs
   
2. **UTILISATEUR ---|> ADMINISTRATEUR** : "est"
   - Un administrateur est un utilisateur (héritage)
   - Cardinalité : 1 vers 1
   
3. **UTILISATEUR ---|> AGENT COLLECTE** : "est"
   - Un agent est un utilisateur (héritage)
   - Cardinalité : 1 vers 1
   
4. **UTILISATEUR ---|> CITOYEN** : "est"
   - Un citoyen est un utilisateur (héritage)
   - Cardinalité : 1 vers 1

### Associations de Localisation
5. **SIGNALEMENT ---◇ (1) ---> (1) LOCALISATION** : "a"
   - Un signalement a une localisation (agrégation)
   - La localisation peut exister sans le signalement
   
6. **LOCALISATION --- (1..*) ---> (1..*) COLLECTE** : "concerne"
   - Une localisation concerne plusieurs collectes
   - Plusieurs à plusieurs

### Associations de Traitement
7. **AGENT COLLECTE --- (1) ---> (1..*) SIGNALEMENT** : "traite"
   - Un agent traite plusieurs signalements
   
8. **AGENT COLLECTE --- (1) ---> (1..*) COLLECTE** : "gère"
   - Un agent gère plusieurs collectes
   
9. **SIGNALEMENT --- (1..*) ---> (1) COLLECTE** : "génère"
   - Un signalement peut générer plusieurs collectes

### Associations de Communication
10. **UTILISATEUR --- (1) ---> (1..*) NOTIFICATION** : "reçoit"
    - Un utilisateur reçoit plusieurs notifications
    
11. **AGENT COLLECTE --- (1) ---> (1..*) NOTIFICATION** : "envoie"
    - Un agent envoie plusieurs notifications

### Associations de Contenu
12. **UTILISATEUR ---◆ (1) ---> (1) PROFIL_UTILISATEUR** : "possède"
    - Un utilisateur possède un profil (composition)
    - Le profil ne peut exister sans l'utilisateur
    
13. **SIGNALEMENT ---◆ (1) ---> (0..1) PHOTO** : "contient"
    - Un signalement contient optionnellement une photo
    - La photo ne peut exister sans le signalement

### Associations Éducatives
14. **ADMINISTRATEUR --- (1) ---> (0..*) ARTICLE** : "crée"
    - Un administrateur crée plusieurs articles
    
15. **UTILISATEUR --- (1..*) ---> (0..*) ARTICLE** : "consulte"
    - Un utilisateur consulte plusieurs articles

### Relations de Dépendance (Services)
16. **SIGNALEMENT ..-> SERVICE_NOTIFICATION** : "dépend de"
    - Le signalement dépend du service de notification
    
17. **COLLECTE ..-> SERVICE_GEOLOCALISATION** : "utilise"
    - La collecte utilise le service de géolocalisation
    
18. **UTILISATEUR ..-> SERVICE_AUTHENTIFICATION** : "requiert"
    - L'utilisateur requiert le service d'authentification
    
19. **NOTIFICATION ..-> SERVICE_PUSH** : "utilise"
    - La notification utilise le service de push

## RÉSUMÉ DES TYPES DE RELATIONS

| Type de relation | Symbole | Nombre dans ECO CONGO | Exemple |
|------------------|---------|------------------------|---------|
| **Héritage** | `---|>` | 3 | Administrateur hérite de Utilisateur |
| **Association** | `---` | 6 | Utilisateur crée Signalement |
| **Agrégation** | `---◇` | 3 | Signalement agrège Localisation |
| **Composition** | `---◆` | 3 | Utilisateur compose Profil |
| **Dépendance** | `..->` | 4 | Signalement dépend ServiceNotification |

## LÉGENDE VISUELLE

```
---|>  : Héritage (est un)
---   : Association simple (connecté à)
---◇  : Agrégation (a/partie de)
---◆  : Composition (possède/contient)
..->  : Dépendance (utilise/dépend de)
```

## ÉNUMÉRATIONS

enum Role { CITOYEN, AGENT, ADMINISTRATEUR }
enum Statut { EN_ATTENTE, EN_COURS, COLLECTE, ANNULE }
enum Priorite { FAIBLE, MOYENNE, ELEVEE, URGENTE }
enum TypeContenu { ARTICLE, VIDEO, INFOGRAPHIE, GUIDE }
enum TypeNotif { SIGNALEMENT, COLLECTE, RAPPEL, INFO }
```

## 3. DIAGRAMME DE SÉQUENCE

### 3.1 Signalement d'un dépôt sauvage
```
Citoyen        App Mobile        Système        Agent         Admin
  |                |                |              |             |
  |--Touche "Signaler"------------>|              |             |
  |                |                |              |             |
  |<--Formulaire------------------|              |             |
  |                |                |              |             |
  |--Remplit formulaire---------->|              |             |
  |                |                |              |             |
  |--Prend photo---------------->|              |             |
  |                |                |              |             |
  |--Valide GPS----------------->|              |             |
  |                |                |              |             |
  |--Soumet signalement--------->|              |             |
  |                |                |              |             |
  |                |--Crée signalement---------->|             |
  |                |                |              |             |
  |                |--Notifie agents----------->|             |
  |                |                |              |             |
  |                |--Stocke données---------->|             |
  |                |                |              |             |
  |<--Confirmation----------------|              |             |
  |                |                |              |             |
```

### 3.2 Consultation carte zones critiques
```
Citoyen        App Mobile        Système        Carte API
  |                |                |              |
  |--Touche "Carte"-------------->|              |
  |                |                |              |
  |                |--Demande signalements------>|
  |                |                |              |
  |                |<--Retourne données----------|
  |                |                |              |
  |                |--Génère marqueurs---------->|
  |                |                |              |
  |                |<--Retourne carte------------|
  |                |                |              |sig
  |<--Affiche carte----------------|              |
  |                |                |              |
  |--Touche marqueur------------->|              |
  |                |                |              |
  |<--Affiche détails------------|              |
  |                |                |              |
```

### 3.3 Consultation jours de collecte
```
Citoyen        App Mobile        Système        Calendrier
  |                |                |              |
  |--Touche "Agenda"------------>|              |
  |                |                |              |
  |                |--Demande planning---------->|
  |                |                |              |
  |                |<--Retourne calendrier--------|
  |                |                |              |
  |<--Affiche planning-----------|              |
  |                |                |              |
  |--Sélectionne quartier------->|              |
  |                |                |              |
  |                |--Filtre par quartier-------->|
  |                |                |              |
  |                |<--Retourne planning filtré----|
  |                |                |              |
  |<--Affiche résultat-----------|              |
  |                |                |              |
```

## 4. ARCHITECTURE FLUTTER

### Structure des dossiers
```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   ├── utils/
│   ├── errors/
│   └── themes/
├── data/
│   ├── models/
│   ├── repositories/
│   └── services/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── presentation/
│   ├── providers/
│   ├── screens/
│   ├── widgets/
│   └── router/
└── shared/
    ├── widgets/
    └── services/
```

### Pattern MVVM avec Provider
- **Models**: Entités de données (Utilisateur, Signalement, etc.)
- **View**: Widgets/screens Flutter
- **ViewModel**: Providers pour la gestion d'état
- **Services**: Logique métier et API

## 5. TECHNOLOGIES

### Dépendances Flutter
```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Navigation
  go_router: ^14.2.7
  
  # State Management
  provider: ^6.1.2
  
  # Maps & Location
  google_maps_flutter: ^2.5.3
  geolocator: ^10.1.0
  geocoding: ^2.1.1
  
  # Camera & Image
  camera: ^0.10.5+5
  image_picker: ^1.0.7
  cached_network_image: ^3.3.1
  
  # Firebase
  firebase_core: ^2.24.2
  firebase_auth: ^4.16.0
  cloud_firestore: ^4.14.0
  firebase_storage: ^11.5.6
  
  # UI
  cupertino_icons: ^1.0.8
  font_awesome_flutter: ^10.7.0
  shimmer: ^3.0.0
  
  # Utils
  intl: ^0.18.1
  permission_handler: ^11.1.0
  
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

Cette architecture respecte les principes SOLID et permet une maintenance évolutive du projet ECO CONGO.
