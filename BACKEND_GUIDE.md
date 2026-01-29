# Guide d'Implémentation du Backend - ECO CONGO

## 1. Architecture Backend Recommandée

### 1.1 Stack Technique
```
Backend: Node.js + Express.js ou Python + FastAPI
Base de données: PostgreSQL + Redis (cache)
Authentification: JWT + bcrypt
File Storage: AWS S3 ou Cloudinary
Notifications: Firebase Cloud Messaging 
Cartographie: Google Maps API
Déploiement: Docker + AWS/DigitalOcean
```

### 1.2 Structure des Dossiers
```
backend/
├── src/
│   ├── controllers/     # Logique métier
│   ├── models/         # Modèles de données
│   ├── routes/         # Routes API
│   ├── middleware/     # Auth, validation, etc.
│   ├── services/       # Services externes
│   ├── utils/          # Utilitaires
│   └── config/         # Configuration
├── tests/              # Tests unitaires/intégration
├── migrations/         # Migrations BDD
├── docker/             # Configuration Docker
└── docs/               # Documentation API
```

## 2. Base de Données

### 2.1 Schéma SQL

```sql
-- Table des utilisateurs
CREATE TABLE utilisateurs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    telephone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) DEFAULT 'CITOYEN',
    quartier VARCHAR(100),
    email_verifie BOOLEAN DEFAULT FALSE,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_maj TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des signalements
CREATE TABLE signalements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    utilisateur_id UUID REFERENCES utilisateurs(id),
    description TEXT NOT NULL,
    photo_url VARCHAR(500),
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    priorite VARCHAR(20) DEFAULT 'MOYENNE',
    statut VARCHAR(20) DEFAULT 'EN_ATTENTE',
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_maj TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des collectes
CREATE TABLE collectes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    quartier VARCHAR(100) NOT NULL,
    date_collecte DATE NOT NULL,
    heure_collecte TIME,
    statut VARCHAR(20) DEFAULT 'PLANIFIEE',
    agent_id UUID REFERENCES utilisateurs(id),
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des notifications
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    utilisateur_id UUID REFERENCES utilisateurs(id),
    titre VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50),
    lue BOOLEAN DEFAULT FALSE,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table des articles éducatifs
CREATE TABLE articles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    titre VARCHAR(200) NOT NULL,
    contenu TEXT NOT NULL,
    categorie VARCHAR(100),
    image_url VARCHAR(500),
    auteur VARCHAR(100),
    date_publication TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    statut VARCHAR(20) DEFAULT 'PUBLIE'
);
```

### 2.2 Index de Performance
```sql
CREATE INDEX idx_signalements_utilisateur ON signalements(utilisateur_id);
CREATE INDEX idx_signalements_statut ON signalements(statut);
CREATE INDEX idx_signalements_priorite ON signalements(priorite);
CREATE INDEX idx_collectes_quartier ON collectes(quartier);
CREATE INDEX idx_collectes_date ON collectes(date_collecte);
CREATE INDEX idx_notifications_utilisateur ON notifications(utilisateur_id);
```

## 3. API RESTful

### 3.1 Endpoints d'Authentification

```javascript
// POST /api/auth/register
{
  "nom": "MOUKOKO Giovani",
  "email": "giovani@email.com",
  "telephone": "+243123456789",
  "password": "password123",
  "quartier": "Poto-Poto"
}

// POST /api/auth/login
{
  "email": "giovani@email.com",
  "password": "password123"
}

// Response
{
  "token": "jwt_token_here",
  "utilisateur": {
    "id": "uuid",
    "nom": "MOUKOKO Giovani",
    "email": "giovani@email.com",
    "role": "CITOYEN"
  }
}
```

### 3.2 Endpoints de Signalements

```javascript
// GET /api/signalements
// Query params: ?page=1&limit=10&statut=EN_ATTENTE&priorite=URGENTE

// POST /api/signalements
{
  "description": "Dépôt sauvage dans le quartier",
  "photo": "base64_image_or_url",
  "latitude": -4.2634,
  "longitude": 15.2429,
  "priorite": "ELEVEE"
}

// PUT /api/signalements/:id
{
  "statut": "EN_COURS",
  "agent_id": "uuid_agent"
}
```

### 3.3 Endpoints de Carte

```javascript
// GET /api/carte/signalements
// Query params: ?lat=-4.2634&lng=15.2429&radius=5km

// Response
{
  "signalements": [
    {
      "id": "uuid",
      "description": "Dépôt sauvage",
      "latitude": -4.2634,
      "longitude": 15.2429,
      "priorite": "ELEVEE",
      "statut": "EN_ATTENTE",
      "date_creation": "2024-01-26T10:00:00Z"
    }
  ]
}
```

## 4. Services Essentiels

### 4.1 Service d'Authentification

```javascript
// auth.service.js
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');

class AuthService {
  async register(userData) {
    // Validation des données
    // Hashage du mot de passe
    // Création utilisateur
    // Envoi email de vérification
  }

  async login(email, password) {
    // Vérification identifiants
    // Génération token JWT
    // Mise à jour dernière connexion
  }

  verifyToken(token) {
    // Vérification JWT
    // Retour utilisateur
  }
}
```

### 4.2 Service de Notifications

```javascript
// notification.service.js
const admin = require('firebase-admin');

class NotificationService {
  async sendPushNotification(userId, title, message) {
    const user = await getUserById(userId);
    const fcmToken = user.fcm_token;
    
    await admin.messaging().send({
      token: fcmToken,
      notification: { title, body: message },
      data: { type: 'signalement' }
    });
  }

  async notifyNewSignalement(signalement) {
    const agents = await getAgentsByQuartier(signalement.quartier);
    for (const agent of agents) {
      await this.sendPushNotification(
        agent.id,
        'Nouveau signalement',
        signalement.description
      );
    }
  }
}
```

### 4.3 Service de Stockage

```javascript
// storage.service.js
const AWS = require('aws-sdk');
const multer = require('multer');

class StorageService {
  async uploadImage(file) {
    const params = {
      Bucket: process.env.AWS_BUCKET,
      Key: `signalements/${Date.now()}-${file.originalname}`,
      Body: file.buffer,
      ContentType: file.mimetype
    };
    
    const result = await s3.upload(params).promise();
    return result.Location;
  }

  async deleteImage(imageUrl) {
    const key = imageUrl.split('/').pop();
    await s3.deleteObject({
      Bucket: process.env.AWS_BUCKET,
      Key: `signalements/${key}`
    }).promise();
  }
}
```

## 5. Configuration Essentielle

### 5.1 Variables d'Environnement

```bash
# .env
NODE_ENV=production
PORT=3000

# Base de données
DB_HOST=localhost
DB_PORT=5432
DB_NAME=eco_congo
DB_USER=eco_user
DB_PASSWORD=secure_password

# JWT
JWT_SECRET=your_super_secret_key_here
JWT_EXPIRES_IN=24h

# Services externes
AWS_ACCESS_KEY_ID=your_aws_key
AWS_SECRET_ACCESS_KEY=your_aws_secret
AWS_BUCKET=eco-congo-images

FIREBASE_PROJECT_ID=eco-congo-app
FIREBASE_PRIVATE_KEY=your_firebase_key

# Google Maps
GOOGLE_MAPS_API_KEY=your_google_maps_key

# Email
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email@gmail.com
SMTP_PASSWORD=your_app_password
```

### 5.2 Configuration Docker

```dockerfile
# Dockerfile
FROM node:18-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

EXPOSE 3000

CMD ["npm", "start"]
```

```yaml
# docker-compose.yml
version: '3.8'

services:
  app:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
    depends_on:
      - db
      - redis

  db:
    image: postgres:15
    environment:
      POSTGRES_DB: eco_congo
      POSTGRES_USER: eco_user
      POSTGRES_PASSWORD: secure_password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"

volumes:
  postgres_data:
```

## 6. Sécurité

### 6.1 Middleware de Sécurité

```javascript
// middleware/auth.js
const jwt = require('jsonwebtoken');

const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Token requis' });
  }

  jwt.verify(token, process.env.JWT_SECRET, (err, user) => {
    if (err) return res.status(403).json({ error: 'Token invalide' });
    req.user = user;
    next();
  });
};

const requireRole = (role) => {
  return (req, res, next) => {
    if (req.user.role !== role) {
      return res.status(403).json({ error: 'Permissions insuffisantes' });
    }
    next();
  };
};
```

### 6.2 Validation des Données

```javascript
// middleware/validation.js
const { body, validationResult } = require('express-validator');

const validateSignalement = [
  body('description').isLength({ min: 10 }).withMessage('Description trop courte'),
  body('priorite').isIn(['FAIBLE', 'MOYENNE', 'ELEVEE', 'URGENTE']),
  body('latitude').isFloat({ min: -90, max: 90 }),
  body('longitude').isFloat({ min: -180, max: 180 }),
  
  (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }
    next();
  }
];
```

## 7. Monitoring et Logging

### 7.1 Configuration Winston

```javascript
// logger.js
const winston = require('winston');

const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ filename: 'error.log', level: 'error' }),
    new winston.transports.File({ filename: 'combined.log' }),
    new winston.transports.Console({
      format: winston.format.simple()
    })
  ]
});
```

### 7.2 Health Check

```javascript
// routes/health.js
app.get('/health', async (req, res) => {
  try {
    await db.query('SELECT 1');
    res.status(200).json({
      status: 'healthy',
      timestamp: new Date().toISOString(),
      uptime: process.uptime()
    });
  } catch (error) {
    res.status(503).json({
      status: 'unhealthy',
      error: error.message
    });
  }
});
```

## 8. Tests

### 8.1 Tests Unitaires

```javascript
// tests/auth.test.js
const request = require('supertest');
const app = require('../app');

describe('Auth', () => {
  test('POST /api/auth/register', async () => {
    const response = await request(app)
      .post('/api/auth/register')
      .send({
        nom: 'Test User',
        email: 'test@example.com',
        password: 'password123'
      });
    
    expect(response.status).toBe(201);
    expect(response.body).toHaveProperty('token');
  });
});
```

## 9. Déploiement

### 9.1 CI/CD Pipeline

```yaml
# .github/workflows/deploy.yml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: actions/setup-node@v2
      - run: npm ci
      - run: npm test

  deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to server
        run: |
          docker build -t eco-congo-api .
          docker push ${{ secrets.DOCKER_REGISTRY }}/eco-congo-api
```

## 10. Checklist de Mise en Production

- [ ] Base de données configurée avec migrations
- [ ] Variables d'environnement sécurisées
- [ ] SSL/TLS configuré
- [ ] Monitoring et alertes configurés
- [ ] Sauvegardes automatiques
- [ ] Tests de charge effectués
- [ ] Documentation API complète
- [ ] Plan de reprise d'activité
- [ ] Sécurité auditée
- [ ] Performance optimisée

---

Ce guide vous donne tous les éléments nécessaires pour un backend robuste et sécurisé ! 🚀
