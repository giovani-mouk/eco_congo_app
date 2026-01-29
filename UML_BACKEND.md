# Diagrammes UML - Backend ECO CONGO

## 1. Diagramme de Classes - Backend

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
        +updateProfile()
        +logout()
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
        +create()
        +updateStatus()
        +assignAgent()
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
        +create()
        +update()
        +assignAgent()
    }

    class Notification {
        +UUID id
        +UUID utilisateur_id
        +String titre
        +String message
        +String type
        +Boolean lue
        +Timestamp date_creation
        +send()
        +markAsRead()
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
        +create()
        +publish()
        +archive()
    }

    class AuthController {
        +register()
        +login()
        +getMe()
        +signToken()
    }

    class SignalementController {
        +getAll()
        +create()
        +updateStatus()
    }

    class CollecteController {
        +getAll()
        +create()
        +update()
    }

    class NotificationController {
        +getAll()
        +create()
        +markAsRead()
    }

    class ArticleController {
        +getAll()
        +create()
    }

    class Database {
        +pool
        +query()
        +connect()
        +disconnect()
    }

    class JWTService {
        +signToken()
        +verifyToken()
        +decodeToken()
    }

    class ValidationService {
        +validateEmail()
        +validatePassword()
        +validateCoordinates()
    }

    Utilisateur ||--o{ Signalement : crée
    Utilisateur ||--o{ Notification : reçoit
    Utilisateur ||--o{ Collecte : gère
    Signalement }o--|| Utilisateur : assigné_à
    Collecte }o--|| Utilisateur : assigné_à

    AuthController --> JWTService : utilise
    AuthController --> ValidationService : utilise
    AuthController --> Database : utilise

    SignalementController --> Database : utilise
    SignalementController --> ValidationService : utilise

    CollecteController --> Database : utilise
    CollecteController --> ValidationService : utilise

    NotificationController --> Database : utilise
    NotificationController --> ValidationService : utilise

    ArticleController --> Database : utilise
    ArticleController --> ValidationService : utilise
```

## 2. Diagramme de Séquence - Authentification

```mermaid
sequenceDiagram
    participant Client
    participant AuthController
    participant ValidationService
    participant Database
    participant JWTService

    Client->>AuthController: POST /api/auth/register
    AuthController->>ValidationService: valider données
    ValidationService-->>AuthController: validation OK
    AuthController->>Database: vérifier email existant
    Database-->>AuthController: email non trouvé
    AuthController->>Database: créer utilisateur
    Database-->>AuthController: utilisateur créé
    AuthController->>JWTService: générer token
    JWTService-->>AuthController: token généré
    AuthController-->>Client: 201 Created + token + utilisateur

    Client->>AuthController: POST /api/auth/login
    AuthController->>ValidationService: valider email/password
    ValidationService-->>AuthController: validation OK
    AuthController->>Database: rechercher utilisateur
    Database-->>AuthController: utilisateur trouvé
    AuthController->>Database: vérifier mot de passe
    Database-->>AuthController: mot de passe valide
    AuthController->>JWTService: générer token
    JWTService-->>AuthController: token généré
    AuthController-->>Client: 200 OK + token + utilisateur
```

## 3. Diagramme de Séquence - Signalement

```mermaid
sequenceDiagram
    participant Citoyen
    participant SignalementController
    participant Database
    participant Agent
    participant NotificationService

    Citoyen->>SignalementController: POST /api/signalements
    SignalementController->>Database: insérer signalement
    Database-->>SignalementController: signalement créé
    SignalementController-->>Citoyen: 201 Created + signalement

    Agent->>SignalementController: PUT /api/signalements/:id/status
    SignalementController->>Database: mettre à jour statut
    Database-->>SignalementController: statut mis à jour
    SignalementController->>NotificationService: notifier citoyen
    NotificationService-->>SignalementController: notification envoyée
    SignalementController-->>Agent: 200 OK + signalement mis à jour
```

## 4. Diagramme de Déploiement

```mermaid
graph TB
    subgraph "Client"
        Flutter[Flutter App]
    end

    subgraph "Load Balancer"
        LB[Nginx/AWS ALB]
    end

    subgraph "Backend"
        API[Node.js API]
        Auth[Auth Service]
        Notification[Notification Service]
    end

    subgraph "Database"
        PG[(PostgreSQL)]
        Redis[(Redis Cache)]
    end

    subgraph "External Services"
        FCM[Firebase Cloud Messaging]
        Maps[Google Maps API]
        Storage[File Storage]
    end

    Flutter --> LB
    LB --> API
    API --> Auth
    API --> Notification
    API --> PG
    API --> Redis
    Notification --> FCM
    API --> Maps
    API --> Storage
```

## 5. Diagramme d'Architecture Microservices

```mermaid
graph LR
    subgraph "API Gateway"
        GW[Express Gateway]
    end

    subgraph "Services"
        AUTH[Auth Service]
        SIGN[Signalement Service]
        COLL[Collecte Service]
        NOTIF[Notification Service]
        ART[Article Service]
    end

    subgraph "Data Layer"
        AUTH_DB[(Auth DB)]
        SIG_DB[(Signalement DB)]
        COLL_DB[(Collecte DB)]
        NOTIF_DB[(Notification DB)]
        ART_DB[(Article DB)]
    end

    subgraph "External"
        FCM[Firebase]
        MAPS[Maps API]
        STORAGE[Storage]
    end

    GW --> AUTH
    GW --> SIGN
    GW --> COLL
    GW --> NOTIF
    GW --> ART

    AUTH --> AUTH_DB
    SIGN --> SIG_DB
    COLL --> COLL_DB
    NOTIF --> NOTIF_DB
    ART --> ART_DB

    NOTIF --> FCM
    SIGN --> MAPS
    SIGN --> STORAGE
```

## 6. Diagramme d'États - Signalement

```mermaid
stateDiagram-v2
    [*] --> EN_ATTENTE: Création
    EN_ATTENTE --> EN_COURS: Assigné à un agent
    EN_COURS --> TRAITE: Traitement terminé
    EN_COURS --> ANNULE: Annulation
    TRAITE --> [*]
    ANNULE --> [*]
    
    note right of EN_ATTENTE
        Statut initial
        En attente d'assignation
    end note
    
    note right of EN_COURS
        Agent assigné
        Traitement en cours
    end note
```

## 7. Diagramme de Flux de Données

```mermaid
flowchart TD
    A[Client Flutter] --> B[API Gateway]
    B --> C{Authentification}
    C -->|Non authentifié| D[Auth Controller]
    C -->|Authentifié| E[Controllers]
    
    D --> F[JWT Token]
    F --> A
    
    E --> G[Signalement Controller]
    E --> H[Collecte Controller]
    E --> I[Notification Controller]
    E --> J[Article Controller]
    
    G --> K[PostgreSQL]
    H --> K
    I --> K
    J --> K
    
    I --> L[Firebase Cloud Messaging]
    L --> A
    
    G --> M[File Storage]
    H --> N[Google Maps API]
```

## 8. Modèle Entité-Association (MCD)

```mermaid
erDiagram
    UTILISATEUR {
        uuid id PK
        varchar nom
        varchar email UK
        varchar telephone
        varchar password_hash
        varchar role
        varchar quartier
        boolean email_verifie
        varchar fcm_token
        timestamp date_creation
        timestamp date_maj
    }

    SIGNALEMENT {
        uuid id PK
        uuid utilisateur_id FK
        uuid agent_id FK
        text description
        varchar photo_url
        decimal latitude
        decimal longitude
        varchar priorite
        varchar statut
        timestamp date_creation
        timestamp date_maj
    }

    COLLECTE {
        uuid id PK
        varchar quartier
        date date_collecte
        time heure_collecte
        varchar statut
        uuid agent_id FK
        timestamp date_creation
        timestamp date_maj
    }

    NOTIFICATION {
        uuid id PK
        uuid utilisateur_id FK
        varchar titre
        text message
        varchar type
        boolean lue
        timestamp date_creation
    }

    ARTICLE {
        uuid id PK
        varchar titre
        text contenu
        varchar categorie
        varchar image_url
        varchar auteur
        timestamp date_publication
        varchar statut
    }

    UTILISATEUR ||--o{ SIGNALEMENT : crée
    UTILISATEUR ||--o{ COLLECTE : gère
    UTILISATEUR ||--o{ NOTIFICATION : reçoit
    SIGNEMENT }o--|| UTILISATEUR : assigné_à
    COLLECTE }o--|| UTILISATEUR : assigné_à
```

---

**Note**: Ces diagrammes couvrent l'architecture complète du backend ECO CONGO, incluant les classes, les flux de données, les séquences d'authentification et de signalement, ainsi que l'architecture de déploiement.
