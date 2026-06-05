# PharmaSN

Application complète de gestion de pharmacies au Sénégal — Mobile Flutter + Backend FastAPI + Interface admin web.

---

## Architecture

```
┌─────────────────────────────────────┐
│      Application mobile Flutter     │
│      Visiteurs & Pharmaciens        │
└──────────────┬──────────────────────┘
               │ HTTP/REST + JWT
               ▼
┌─────────────────────────────────────┐
│      Backend API  (FastAPI)         │
│      Port 8000                      │
└──────────────┬──────────────────────┘
               │
       ┌───────┴───────┐
       ▼               ▼
┌────────────┐  ┌──────────────────────┐
│ PostgreSQL │  │  Admin Web (FastAPI)  │
│  Port 5432 │  │  Port 8001           │
└────────────┘  └──────────────────────┘
```

| Service | Technologie | Port | Rôle |
|---|---|---|---|
| `backend` | FastAPI + SQLAlchemy | 8000 | API REST pour le mobile |
| `admin_web` | FastAPI + Jinja2 | 8001 | Interface web admin uniquement |
| `db` | PostgreSQL 16 | 5432 | Base de données centrale |
| `pgadmin` | pgAdmin 4 | 5050 | Admin DB (optionnel) |

---

## Lancer le projet localement

### Prérequis

- [Docker & Docker Compose](https://docs.docker.com/get-docker/) — pour la base de données, le backend et l'admin web
- [Flutter 3.0+](https://flutter.dev/docs/get-started/install) — uniquement pour l'application mobile

### 1. Configurer l'environnement

```bash
cp .env.example .env
```

Pour le développement, les valeurs par défaut suffisent (aucune modification nécessaire).

### 2. Démarrer tous les services

```bash
docker compose up -d
```

Au premier démarrage, Docker exécute automatiquement dans l'ordre :
1. Les migrations Alembic (création des tables)
2. Le seed (admin + catalogue de 30 médicaments + 6 pharmacies de démo)
3. Les serveurs FastAPI (backend port 8000, admin web port 8001)

Vérifier que tout tourne :

```bash
docker compose ps
```

Sortie attendue :

```
NAME                 STATUS
pharmasn_db          Up (healthy)
pharmasn_backend     Up
pharmasn_admin       Up
```

Consulter les logs en cas de problème :

```bash
docker compose logs backend -f
docker compose logs admin_web -f
```

### 3. Ouvrir l'interface web admin

Ouvrir le navigateur sur **http://localhost:8001**

Se connecter avec :
- **Email :** `admin@pharmasn.sn`
- **Mot de passe :** `admin123`

L'interface permet de :
- Gérer les pharmacies (vérifier, suspendre)
- Gérer le catalogue de médicaments (ajouter, modifier)
- Gérer les utilisateurs (activer, désactiver)
- Importer des médicaments en CSV

### 4. Lancer l'application mobile Flutter (optionnel)

```bash
flutter pub get
flutter run
```

L'URL du backend dans [lib/core/api/api_client.dart](lib/core/api/api_client.dart) :

```
http://10.0.2.2:8000/api/v1    ← Android émulateur
http://<IP_MACHINE>:8000/api/v1 ← Appareil physique / iOS
```

> Pour trouver votre IP locale : `ip route get 1 | awk '{print $7}'` (Linux) ou `ipconfig getifaddr en0` (macOS)

---

## Accès

| Interface | URL | Identifiants |
|---|---|---|
| API Swagger | http://localhost:8000/docs | — |
| Admin Web | http://localhost:8001 | `admin@pharmasn.sn` / `admin123` |
| pgAdmin (optionnel) | http://localhost:5050 | voir `.env` |

Les pharmaciens s'inscrivent depuis l'application mobile ou sont pré-créés par le seed (voir ci-dessous).

---

## Données de démonstration (seed)

Le seed s'exécute automatiquement au démarrage Docker. Il crée un **catalogue de 30 médicaments**, **1 compte admin** et **6 comptes pharmaciens** avec leur pharmacie et leur stock.

### Compte admin

| Email | Mot de passe | Rôle |
|---|---|---|
| `admin@pharmasn.sn` | `admin123` | Admin |

### Comptes pharmaciens de démo

| Email | Mot de passe | Pharmacie | Région | Vérifiée |
|---|---|---|---|---|
| `pharmacie.plateau@pharmasn.sn` | `pharma123` | Pharmacie du Plateau | Dakar | Oui |
| `pharmacie.liberte6@pharmasn.sn` | `pharma123` | Pharmacie Liberté 6 | Dakar | Oui |
| `pharmacie.centrale.thies@pharmasn.sn` | `pharma123` | Pharmacie Centrale de Thiès | Thiès | Oui |
| `pharmacie.touba@pharmasn.sn` | `pharma123` | Pharmacie Keur Momar Touba | Diourbel | Oui |
| `pharmacie.elhaj@pharmasn.sn` | `pharma123` | Pharmacie El Hadj | Saint-Louis | Non |
| `pharmacie.paix.ziguinchor@pharmasn.sn` | `pharma123` | Pharmacie de la Paix | Ziguinchor | Non |

Chaque pharmacie dispose d'un stock de 7 à 8 médicaments avec des quantités variées.

### Relancer le seed manuellement

```bash
docker exec pharmasn_backend python seed.py
```

> Le seed est **idempotent** : il ne crée que les entrées manquantes.

---

## Structure du projet

```
sn_medocs/
├── backend/                    # API REST FastAPI
│   ├── app/
│   │   ├── api/v1/             # Endpoints (auth, pharmacies, medicaments, admin)
│   │   ├── core/               # Config, DB, sécurité JWT
│   │   ├── models/             # SQLAlchemy (User, Pharmacy, Medicament…)
│   │   ├── schemas/            # Pydantic v2
│   │   └── services/           # Import CSV
│   ├── alembic/                # Migrations
│   ├── seed.py                 # Données initiales
│   └── Dockerfile
│
├── admin_web/                  # Interface web admin
│   ├── app/
│   │   ├── routes/             # Dashboard, pharmacies, médicaments, utilisateurs
│   │   └── templates/          # HTML Jinja2
│   └── Dockerfile
│
├── lib/                        # Application Flutter
│   ├── core/api/               # Client HTTP avec JWT
│   ├── models/                 # PharmacyModel, MedicamentReference…
│   ├── providers/              # AuthProvider, PharmacyProvider, CatalogueProvider
│   └── screens/                # Visiteur, Pharmacien, Login, Register…
│
├── docker-compose.yml
└── .env.example
```

---

## API — Endpoints principaux

### Authentification

```
POST  /api/v1/auth/login              Corps : {email, password}
POST  /api/v1/auth/register           Corps : {email, password, role}
```

### Pharmacies

```
GET   /api/v1/pharmacies              Liste (filtres : region, verified_only)
GET   /api/v1/pharmacies/{id}         Détail
POST  /api/v1/pharmacies              Créer (auth : pharmacien)
PUT   /api/v1/pharmacies/{id}         Modifier (auth : propriétaire)
PUT   /api/v1/pharmacies/{id}/horaires  Mettre à jour les horaires
```

### Médicaments

```
GET   /api/v1/catalogue               Catalogue global
GET   /api/v1/pharmacies/{id}/medicaments  Stock d'une pharmacie
POST  /api/v1/pharmacies/{id}/medicaments  Ajouter au stock (auth : pharmacien)
PUT   /api/v1/pharmacies/{id}/medicaments/{med_id}  Modifier disponibilité
POST  /api/v1/pharmacies/{id}/medicaments/import-csv  Import CSV
GET   /api/v1/search?q=doliprane      Recherche cross-pharmacies
```

### Admin (auth : admin uniquement)

```
GET   /api/v1/admin/stats             Statistiques globales
GET   /api/v1/admin/pharmacies        Toutes les pharmacies
PUT   /api/v1/admin/pharmacies/{id}/verify  Vérifier / suspendre
GET   /api/v1/admin/users             Liste des utilisateurs
PUT   /api/v1/admin/users/{id}/status Activer / désactiver
GET   /api/v1/admin/catalogue         Catalogue global
POST  /api/v1/admin/catalogue         Ajouter au catalogue
```

---

## Import CSV médicaments

Format accepté (séparateur auto-détecté, colonnes flexibles) :

```
nom_commercial,dci,categorie,dosage,forme_pharmaceutique,prix,disponible
Doliprane 1000mg,Paracétamol,Antalgique,1000 mg,Comprimes,2.50,true
Amoxicilline 500mg,Amoxicilline,Antibiotique,500 mg,Gelule,4.80,true
```

Upload via l'admin web : **Pharmacies → Détail → Importer CSV**
ou via l'API : `POST /api/v1/pharmacies/{id}/medicaments/import-csv`

---

## Commandes utiles

### Docker

```bash
docker compose up -d                        # Démarrer
docker compose down                         # Arrêter
docker compose logs backend -f              # Logs backend
docker compose logs admin_web -f            # Logs admin web
docker compose restart backend              # Relancer un service
```

### Base de données

```bash
# Accéder à PostgreSQL
docker exec -it pharmasn_db psql -U pharmasn -d pharmasn

# Lister les tables
\dt

# Consulter les pharmacies
SELECT id, nom, region, is_verified FROM pharmacies;

# Consulter les médicaments du catalogue
SELECT nom_commercial, categorie, prix_indicatif FROM medicaments_catalogue;

# Sauvegarder
docker exec pharmasn_db pg_dump -U pharmasn pharmasn > backup.sql
```

### Flutter

```bash
flutter pub get         # Installer les dépendances
flutter analyze         # Analyser le code
dart format lib/        # Formater
flutter build apk --release  # Build Android
```

---

## Variables d'environnement

Voir `.env.example` pour la liste complète. Variables essentielles :

| Variable | Description | Défaut |
|---|---|---|
| `POSTGRES_PASSWORD` | Mot de passe PostgreSQL | `pharmasn_pass` |
| `SECRET_KEY` | Clé JWT — **à changer en production** | valeur exemple |
| `DEBUG` | Mode debug FastAPI | `false` |
| `CORS_ORIGINS` | Origines CORS autorisées | `*` |

Générer une clé sécurisée pour la production :

```bash
openssl rand -hex 32
```

---

## Checklist production

- [ ] `SECRET_KEY` générée avec `openssl rand -hex 32`
- [ ] `DEBUG=false` dans `.env`
- [ ] `CORS_ORIGINS` restreint à l'URL réelle de l'app
- [ ] URL API mise à jour dans `lib/core/api/api_client.dart`
- [ ] PostgreSQL sur un serveur dédié (pas le conteneur Docker)
- [ ] HTTPS configuré sur le backend
- [ ] Sauvegardes automatiques de la base activées
