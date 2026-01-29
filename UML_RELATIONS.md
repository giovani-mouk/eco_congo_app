# DIAGRAMMES UML - RELATIONS D'INCLUSION ET D'EXTENSION
## PROJET ECO CONGO

---

## 1. DIAGRAMME DE CAS D'UTILISATION AVEC RELATIONS

```mermaid
graph TD
    subgraph "Système ECO CONGO"
        UC1[CU-01: Gestion du compte]
        UC2[CU-02: Signalement de déchets]
        UC3[CU-03: Consultation carte]
        UC4[CU-04: Gestion calendrier]
        UC5[CU-05: Section éducative]
        UC6[CU-06: Gestion profil]
        UC7[CU-07: Gestion notifications]
        UC8[CU-08: Déconnexion]
        
        UC1_1[<<include>> S'inscrire]
        UC1_2[<<include>> Se connecter]
        UC1_3[<<include>> Consulter profil]
        
        UC2_1[<<include>> Prendre photo]
        UC2_2[<<include>> Localiser]
        UC2_3[<<include>> Décrire]
        
        UC3_1[<<include>> Afficher marqueurs]
        UC3_2[<<include>> Filtrer]
        UC3_3[<<include>> Zoomer]
        
        UC4_1[<<include>> Consulter calendrier]
        UC4_2[<<include>> Filtrer par quartier]
        UC4_3[<<include>> Modifier statut]
        
        UC5_1[<<include>> Consulter articles]
        UC5_2[<<include>> Partager]
        UC5_3[<<include>> Marquer favori]
        
        UC6_1[<<include>> Modifier informations]
        UC6_2[<<include>> Valider changements]
        
        UC7_1[<<include>> Recevoir notification]
        UC7_2[<<include>> Marquer comme lu]
        UC7_3[<<include>> Envoyer notification]
    end
    
    subgraph "Acteurs"
        CITOYEN[CITOYEN]
        AGENT[AGENT COLLECTE]
        ADMIN[ADMINISTRATEUR]
    end
    
    %% Relations d'inclusion
    UC1 --> UC1_1
    UC1 --> UC1_2
    UC1 --> UC1_3
    
    UC2 --> UC2_1
    UC2 --> UC2_2
    UC2 --> UC2_3
    
    UC3 --> UC3_1
    UC3 --> UC3_2
    UC3 --> UC3_3
    
    UC4 --> UC4_1
    UC4 --> UC4_2
    UC4 --> UC4_3
    
    UC5 --> UC5_1
    UC5 --> UC5_2
    UC5 --> UC5_3
    
    UC6 --> UC6_1
    UC6 --> UC6_2
    
    UC7 --> UC7_1
    UC7 --> UC7_2
    UC7 --> UC7_3
    
    %% Relations d'extension
    UC4_3 -.->|<<extend>>| UC4
    UC7_3 -.->|<<extend>>| UC7
    
    %% Acteurs aux cas d'utilisation
    CITOYEN --> UC1
    CITOYEN --> UC2
    CITOYEN --> UC3
    CITOYEN --> UC4
    CITOYEN --> UC5
    CITOYEN --> UC6
    CITOYEN --> UC7
    CITOYEN --> UC8
    
    AGENT --> UC1
    AGENT --> UC3
    AGENT --> UC4
    AGENT --> UC6
    AGENT --> UC7
    AGENT --> UC8
    
    ADMIN --> UC1
    ADMIN --> UC5
    ADMIN --> UC6
    ADMIN --> UC7
    ADMIN --> UC8
```

---

## 2. DIAGRAMME DE CLASSES AVEC RELATIONS D'HÉRITAGE

```mermaid
classDiagram
    class Utilisateur {
        +UUID id
        +String nom
        +String email
        +String telephone
        +String password_hash
        +String role
        +String quartier
        +Boolean email_verifie
        +String fcm_token
        +Timestamp date_creation
        +Timestamp date_maj
        +register()
        +login()
        +logout()
        +updateProfile()
    }
    
    class Citoyen {
        +signalerDechets()
        +consulterCarte()
        +consulterAgenda()
        +accederEducation()
        +recevoirNotifications()
    }
    
    class Agent {
        +gererSignalements()
        +mettreAJourStatut()
        +planifierCollectes()
        +voirItineraire()
        +envoyerNotifications()
    }
    
    class Administrateur {
        +configurerSysteme()
        +gererUtilisateurs()
        +genererRapports()
        +modererContenu()
        +envoyerNotificationsGlobales()
    }
    
    class Signalement {
        +UUID id
        +UUID utilisateur_id
        +UUID agent_id
        +String description
        +String photo_url
        +Decimal latitude
        +Decimal longitude
        +String priorite
        +String statut
        +Timestamp date_creation
        +Timestamp date_maj
        +creer()
        +mettreAJourStatut()
        +assignerAgent()
    }
    
    class Collecte {
        +UUID id
        +String quartier
        +Date date_collecte
        +Time heure_collecte
        +String statut
        +UUID agent_id
        +Timestamp date_creation
        +Timestamp date_maj
        +planifier()
        +mettreAJour()
        +assignerAgent()
    }
    
    class Notification {
        +UUID id
        +UUID utilisateur_id
        +String titre
        +String message
        +String type
        +Boolean lue
        +Timestamp date_creation
        +envoyer()
        +marquerCommeLu()
    }
    
    class Article {
        +UUID id
        +String titre
        +String contenu
        +String categorie
        +String image_url
        +String auteur
        +Timestamp date_publication
        +String statut
        +creer()
        +publier()
        +partager()
    }
    
    %% Relations d'héritage
    Utilisateur <|-- Citoyen
    Utilisateur <|-- Agent
    Utilisateur <|-- Administrateur
    
    %% Relations d'association
    Citoyen "1" -- "0..*" Signalement : cree
    Signalement "0..*" -- "1" Agent : assigne_a
    Agent "1" -- "0..*" Collecte : gere
    Utilisateur "1" -- "0..*" Notification : recoit
    Administrateur "1" -- "0..*" Article : cree
```

---

## 3. DIAGRAMME DE SÉQUENCE AVEC RELATIONS D'EXTENSION

```mermaid
sequenceDiagram
    participant C as Citoyen
    participant API as API Backend
    participant DB as Base de données
    participant Notif as Service Notification
    participant Agent as Agent Collecte
    
    Note over C,Agent: Scénario nominal de signalement
    
    C->>API: POST /api/signalements
    API->>DB: Vérifier utilisateur
    DB-->>API: Utilisateur valide
    API->>DB: Insérer signalement
    DB-->>API: Signalement créé
    API->>Notif: Notifier agents disponibles
    Notif->>Agent: Push notification
    API-->>C: 201 Created + confirmation
    
    Note over C,Agent: Extension: Assignation automatique
    
    alt Agent disponible le plus proche
        Agent->>API: PUT /api/signalements/:id/status
        API->>DB: Mettre à jour statut
        DB-->>API: Statut mis à jour
        API->>Notif: Notifier citoyen
        Notif->>C: Signalement en cours
        API-->>Agent: 200 OK
    end
```

---

## 4. DIAGRAMME D'ACTIVITÉ AVEC DÉCISIONS

```mermaid
flowchart TD
    A[Début: Utilisateur connecté] --> B{Type d'utilisateur?}
    
    B -->|Citoyen| C[Menu principal citoyen]
    B -->|Agent| D[Menu principal agent]
    B -->|Administrateur| E[Menu principal admin]
    
    C --> F{Action choisie?}
    F -->|Signaler déchets| G[Processus de signalement]
    F -->|Voir carte| H[Afficher carte interactive]
    F -->|Consulter agenda| I[Afficher calendrier collectes]
    F -->|Éducation| J[Accéder articles éducatifs]
    F -->|Profil| K[Gérer profil]
    
    G --> L{Photo prise?}
    L -->|Oui| M[Localisation automatique]
    L -->|Non| N[Saisie manuelle localisation]
    M --> O[Décrire déchets]
    N --> O
    O --> P[Définir priorité]
    P --> Q[Envoyer signalement]
    Q --> R[Confirmation + notification agents]
    
    D --> S{Action choisie?}
    S -->|Voir signalements| T[Liste signalements assignés]
    S -->|Mettre à jour statut| U[Modifier statut signalement]
    S -->|Voir itinéraire| V[Planifier route]
    S -->|Consulter agenda| W[Voir calendrier collectes]
    
    U --> X{Nouveau statut}
    X -->|En cours| Y[Notifier citoyen]
    X -->|Traité| Z[Archiver signalement]
    X -->|Annulé| AA[Motif obligatoire]
    
    E --> AB{Action choisie?}
    AB -->|Gérer utilisateurs| AC[Administration comptes]
    AB -->|Configurer système| AD[Paramètres système]
    AB -->|Générer rapports| AE[Créer rapports]
    AB -->|Envoyer notifs| AF[Notifications globales]
    
    R --> G
    Y --> T
    Z --> T
    AA --> T
    T --> S
    V --> S
    W --> S
    AC --> AB
    AD --> AB
    AE --> AB
    AF --> AB
    
    H --> F
    I --> F
    J --> F
    K --> F
```

---

## 5. DIAGRAMME DE COMPOSANTS AVEC DÉPENDANCES

```mermaid
graph TB
    subgraph "Frontend Flutter"
        UI[Interface Utilisateur]
        NAV[Navigateur]
        AUTH[Service Auth]
        MAP[Service Carte]
        CAM[Service Caméra]
        NOTIF_UI[Service Notifications]
    end
    
    subgraph "Backend API"
        GATEWAY[API Gateway]
        AUTH_CTRL[Auth Controller]
        SIGN_CTRL[Signalement Controller]
        COLL_CTRL[Collecte Controller]
        NOTIF_CTRL[Notification Controller]
        ART_CTRL[Article Controller]
    end
    
    subgraph "Services Backend"
        JWT[Service JWT]
        VALID[Service Validation]
        UPLOAD[Service Upload]
        GEO[Service Géolocalisation]
        PUSH[Service Push]
    end
    
    subgraph "Data Layer"
        PG[(PostgreSQL)]
        REDIS[(Redis Cache)]
        STORAGE[(File Storage)]
    end
    
    subgraph "External Services"
        FCM[Firebase Cloud Messaging]
        MAPS_API[Google Maps API]
        EMAIL[Service Email]
    end
    
    %% Dépendances frontend
    UI --> AUTH
    UI --> MAP
    UI --> CAM
    UI --> NOTIF_UI
    NAV --> UI
    
    %% Dépendances backend
    GATEWAY --> AUTH_CTRL
    GATEWAY --> SIGN_CTRL
    GATEWAY --> COLL_CTRL
    GATEWAY --> NOTIF_CTRL
    GATEWAY --> ART_CTRL
    
    AUTH_CTRL --> JWT
    AUTH_CTRL --> VALID
    SIGN_CTRL --> UPLOAD
    SIGN_CTRL --> GEO
    NOTIF_CTRL --> PUSH
    
    %% Dépendances services
    AUTH_CTRL --> PG
    SIGN_CTRL --> PG
    COLL_CTRL --> PG
    NOTIF_CTRL --> PG
    ART_CTRL --> PG
    
    AUTH_CTRL --> REDIS
    SIGN_CTRL --> REDIS
    COLL_CTRL --> REDIS
    
    UPLOAD --> STORAGE
    PUSH --> FCM
    GEO --> MAPS_API
    AUTH_CTRL --> EMAIL
```

---

## 6. TABLEAU RÉCAPITULATIF DES RELATIONS

### Relations d'Inclusion (<<include>>)
| Cas d'utilisation principal | Cas d'utilisation inclus | Description |
|-----------------------------|-------------------------|-------------|
| CU-01: Gestion du compte | S'inscrire, Se connecter, Consulter profil | Fonctionnalités de base de gestion de compte |
| CU-02: Signalement de déchets | Prendre photo, Localiser, Décrire | Étapes obligatoires du processus de signalement |
| CU-03: Consultation carte | Afficher marqueurs, Filtrer, Zoomer | Fonctionnalités de navigation sur la carte |
| CU-04: Gestion calendrier | Consulter calendrier, Filtrer, Modifier statut | Actions de base sur le calendrier |
| CU-05: Section éducative | Consulter articles, Partager, Marquer favori | Interactions avec le contenu éducatif |
| CU-06: Gestion profil | Modifier informations, Valider changements | Processus de mise à jour du profil |
| CU-07: Gestion notifications | Recevoir, Marquer comme lu, Envoyer | Cycle de vie des notifications |

### Relations d'Extension (<<extend>>)
| Cas d'utilisation de base | Cas d'utilisation étendu | Condition |
|---------------------------|---------------------------|-----------|
| CU-04: Gestion calendrier | Modifier statut | Si utilisateur est agent |
| CU-07: Gestion notifications | Envoyer notification | Si utilisateur est admin/agent |

### Relations d'Héritage
| Classe parente | Classes filles | Description |
|----------------|----------------|-------------|
| Utilisateur | Citoyen, Agent, Administrateur | Spécialisation selon le rôle |

### Relations d'Association
| Classe source | Classe cible | Cardinalité | Description |
|----------------|--------------|-------------|-------------|
| Citoyen | Signalement | 1 → 0..* | Un citoyen peut créer plusieurs signalements |
| Signalement | Agent | 0..* → 1 | Un signalement peut être assigné à un agent |
| Agent | Collecte | 1 → 0..* | Un agent gère plusieurs collectes |
| Utilisateur | Notification | 1 → 0..* | Un utilisateur reçoit plusieurs notifications |
| Administrateur | Article | 1 → 0..* | Un admin crée plusieurs articles |

---

## 7. EXPLICATION DES RELATIONS

### Inclusion (<<include>>)
- **Définition** : Le cas d'utilisation inclus est **obligatoire** pour le cas d'utilisation principal
- **Exemple** : Pour "Gérer le compte", "S'inscrire" et "Se connecter" sont des étapes indispensables
- **Impact** : Le cas d'utilisation principal ne peut pas être réalisé sans les cas inclus

### Extension (<<extend>>)
- **Définition** : Le cas d'utilisation étendu est **optionnel** et s'exécute dans des conditions spécifiques
- **Exemple** : "Modifier statut" étend "Gestion calendrier" uniquement pour les agents
- **Impact** : Le cas d'utilisation principal fonctionne sans l'extension, mais l'extension ajoute des fonctionnalités spécifiques

### Héritage
- **Définition** : Relation "est-un" entre classes
- **Exemple** : Un "Citoyen" **est un** "Utilisateur" avec des fonctionnalités spécifiques
- **Impact** : Les classes filles héritent des propriétés et méthodes de la classe parente

### Association
- **Définition** : Relation structurelle entre classes
- **Exemple** : Un "Citoyen" **crée** des "Signalements"
- **Impact** : Définit comment les objets interagissent et sont connectés

---

Ces diagrammes et relations permettent de comprendre clairement l'architecture du système ECO CONGO, les dépendances entre les différentes parties et comment les fonctionnalités s'articulent entre elles.
