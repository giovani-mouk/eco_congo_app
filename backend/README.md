# ECO CONGO Backend (API REST)

Backend REST pour ECO CONGO (sans interface), basé sur **Node.js + Express** et **PostgreSQL**.

## 1) Prérequis

- Docker + Docker Compose (recommandé)
- OU Node.js 18+ et PostgreSQL 15+

## 2) Configuration

Copie/ajuste les variables d’environnement :

- `.env` (déjà présent)
- `.env.example`

Variables clés :
- `PORT` (par défaut `3000`)
- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`
- `JWT_SECRET`, `JWT_EXPIRES_IN`

## 3) Démarrage avec Docker (recommandé)

Depuis le dossier `backend/` :

1. Lancer Postgres + API :
   - `docker compose up`

2. Vérifier la santé :
   - `GET http://localhost:3000/health`

La base est initialisée via `db/init.sql`.

## 4) Endpoints disponibles

### 4.1 Health
- `GET /health`

### 4.2 Auth
- `POST /api/auth/register`
- `POST /api/auth/login`
- `GET /api/auth/me` (Bearer token)

### 4.3 Signalements
- `GET /api/signalements` (Bearer token)
  - Query: `statut`, `priorite`
- `POST /api/signalements` (Bearer token)
- `PUT /api/signalements/:id/status` (AGENT|ADMINISTRATEUR)

### 4.4 Collectes
- `GET /api/collectes` (Bearer token)
  - Query: `quartier`, `from`, `to`
- `POST /api/collectes` (ADMINISTRATEUR)
- `PUT /api/collectes/:id` (ADMINISTRATEUR)

### 4.5 Notifications
- `GET /api/notifications` (Bearer token)
- `POST /api/notifications` (ADMINISTRATEUR)
- `PUT /api/notifications/:id/read` (Bearer token)

### 4.6 Articles
- `GET /api/articles` (Bearer token)
  - Query: `categorie`
- `POST /api/articles` (ADMINISTRATEUR)

## 5) Exemples de requêtes

### Register
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"nom":"MOUKOKO Giovani","email":"giovani@email.com","password":"password123","telephone":"+242061234567","quartier":"Poto-Poto"}'
```

### Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"giovani@email.com","password":"password123"}'
```

### Auth me
```bash
curl http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer <TOKEN>"
```

## 6) Notes

- Par défaut, lors du `register`, le rôle est `CITOYEN`.
- Pour tester les routes `ADMINISTRATEUR`/`AGENT`, il faut mettre à jour la colonne `role` dans la table `utilisateurs`.
