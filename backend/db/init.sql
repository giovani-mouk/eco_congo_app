CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE IF NOT EXISTS utilisateurs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  telephone VARCHAR(20),
  password_hash VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'CITOYEN',
  quartier VARCHAR(100),
  email_verifie BOOLEAN NOT NULL DEFAULT FALSE,
  fcm_token VARCHAR(500),
  date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_maj TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS signalements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  utilisateur_id UUID NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE,
  agent_id UUID REFERENCES utilisateurs(id) ON DELETE SET NULL,
  description TEXT NOT NULL,
  photo_url VARCHAR(500),
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  priorite VARCHAR(20) NOT NULL DEFAULT 'MOYENNE',
  statut VARCHAR(20) NOT NULL DEFAULT 'EN_ATTENTE',
  date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_maj TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS collectes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quartier VARCHAR(100) NOT NULL,
  date_collecte DATE NOT NULL,
  heure_collecte TIME,
  statut VARCHAR(20) NOT NULL DEFAULT 'PLANIFIEE',
  agent_id UUID REFERENCES utilisateurs(id) ON DELETE SET NULL,
  date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_maj TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  utilisateur_id UUID NOT NULL REFERENCES utilisateurs(id) ON DELETE CASCADE,
  titre VARCHAR(200) NOT NULL,
  message TEXT NOT NULL,
  type VARCHAR(50),
  lue BOOLEAN NOT NULL DEFAULT FALSE,
  date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS articles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  titre VARCHAR(200) NOT NULL,
  contenu TEXT NOT NULL,
  categorie VARCHAR(100),
  image_url VARCHAR(500),
  auteur VARCHAR(100),
  date_publication TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  statut VARCHAR(20) NOT NULL DEFAULT 'PUBLIE'
);

CREATE INDEX IF NOT EXISTS idx_signalements_utilisateur ON signalements(utilisateur_id);
CREATE INDEX IF NOT EXISTS idx_signalements_statut ON signalements(statut);
CREATE INDEX IF NOT EXISTS idx_signalements_priorite ON signalements(priorite);
CREATE INDEX IF NOT EXISTS idx_collectes_quartier ON collectes(quartier);
CREATE INDEX IF NOT EXISTS idx_collectes_date ON collectes(date_collecte);
CREATE INDEX IF NOT EXISTS idx_notifications_utilisateur ON notifications(utilisateur_id);
