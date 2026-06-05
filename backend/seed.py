"""
Seed initial : crée le compte admin, des comptes pharmaciens de démonstration,
des pharmacies fictives et injecte le catalogue de médicaments.
Usage : python seed.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))

from app.core.database import SessionLocal
from app.core.security import hash_password
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User

# ── Catalogue global ────────────────────────────────────────────────────────
CATALOGUE_INITIAL = [
    # (nom_commercial, dci, categorie, dosage, forme, prix_indicatif)
    ("Doliprane 1000mg",        "Paracétamol",         "Antalgique",          "1000 mg",    "Comprimes",  2.50),
    ("Paracétamol 500mg",       "Paracétamol",         "Antalgique",          "500 mg",     "Comprimes",  1.80),
    ("Amoxicilline 500mg",      "Amoxicilline",        "Antibiotique",        "500 mg",     "Gelule",     4.80),
    ("Amoxicilline 250mg/5ml",  "Amoxicilline",        "Antibiotique",        "250 mg/5ml", "Sirop",      6.50),
    ("Ibuprofène 400mg",        "Ibuprofène",          "Anti-inflammatoire",  "400 mg",     "Comprimes",  3.20),
    ("Métformine 850mg",        "Metformine",          "Antidiabétique",      "850 mg",     "Comprimes",  5.10),
    ("Ventoline 100µg",         "Salbutamol",          "Bronchodilatateur",   "100 µg",     "Spray",      6.90),
    ("Artémether 80mg",         "Artémether",          "Antipaludique",       "80 mg",      "Comprimes",  8.50),
    ("Quinine 300mg",           "Quinine",             "Antipaludique",       "300 mg",     "Comprimes",  4.50),
    ("Cotrimoxazole 480mg",     "Cotrimoxazole",       "Antibiotique",        "480 mg",     "Comprimes",  3.80),
    ("Oméprazole 20mg",         "Oméprazole",          "Gastro-entérologie",  "20 mg",      "Gelule",     4.20),
    ("Amlodipine 5mg",          "Amlodipine",          "Antihypertenseur",    "5 mg",       "Comprimes",  5.50),
    ("Vitamine C 500mg",        "Acide ascorbique",    "Vitamines",           "500 mg",     "Comprimes",  2.00),
    ("SRO (Sels réhydratation)","Chlorure de sodium",  "Réhydratation",       "Sachet",     "Sachet",     0.80),
    ("Albendazole 400mg",       "Albendazole",         "Antiparasitaire",     "400 mg",     "Comprimes",  2.50),
    # Médicaments supplémentaires
    ("Coartem 80/480mg",        "Artémether/Luméfantrine", "Antipaludique",   "80/480 mg",  "Comprimes", 12.00),
    ("Ciprofloxacine 500mg",    "Ciprofloxacine",      "Antibiotique",        "500 mg",     "Comprimes",  7.50),
    ("Métronidazole 500mg",     "Métronidazole",       "Antibiotique",        "500 mg",     "Comprimes",  3.50),
    ("Doxycycline 100mg",       "Doxycycline",         "Antibiotique",        "100 mg",     "Gelule",     6.00),
    ("Glibenclamide 5mg",       "Glibenclamide",       "Antidiabétique",      "5 mg",       "Comprimes",  4.00),
    ("Furosémide 40mg",         "Furosémide",          "Diurétique",          "40 mg",      "Comprimes",  2.80),
    ("Captopril 25mg",          "Captopril",           "Antihypertenseur",    "25 mg",      "Comprimes",  3.60),
    ("Enalapril 10mg",          "Enalapril",           "Antihypertenseur",    "10 mg",      "Comprimes",  4.10),
    ("Fer + Acide Folique",     "Sulfate ferreux",     "Vitamines",           "200 mg",     "Comprimes",  1.50),
    ("Zinc 20mg",               "Sulfate de zinc",     "Vitamines",           "20 mg",      "Comprimes",  1.20),
    ("Mebendazole 100mg",       "Mébendazole",         "Antiparasitaire",     "100 mg",     "Comprimes",  1.90),
    ("Prednisolone 5mg",        "Prednisolone",        "Corticoïde",          "5 mg",       "Comprimes",  3.00),
    ("Loratadine 10mg",         "Loratadine",          "Antihistaminique",    "10 mg",      "Comprimes",  2.70),
    ("Tramadol 100mg",          "Tramadol",            "Antalgique",          "100 mg",     "Comprimes",  6.80),
    ("Diazépam 5mg",            "Diazépam",            "Anxiolytique",        "5 mg",       "Comprimes",  2.30),
]

# ── Comptes pharmaciens de démo ─────────────────────────────────────────────
# (email, password, nom, adresse, region, tel, lat, lon, is_verified, stocks)
# stocks = liste de (nom_commercial du catalogue, prix_local, quantite)
PHARMACIENS_DEMO = [
    {
        "email":    "pharmacie.plateau@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie du Plateau",
            "adresse":    "12 Avenue Léopold Sédar Senghor, Plateau",
            "region":     "Dakar",
            "telephone":  "+221 33 821 45 67",
            "email":      "contact@pharmacie-plateau.sn",
            "latitude":   14.6937,
            "longitude":  -17.4441,
            "is_verified": True,
        },
        "stocks": [
            ("Doliprane 1000mg",    2.50, 150),
            ("Amoxicilline 500mg",  4.80,  80),
            ("Ibuprofène 400mg",    3.20, 120),
            ("Oméprazole 20mg",     4.20,  60),
            ("Coartem 80/480mg",   12.00,  40),
            ("Vitamine C 500mg",    2.00, 200),
            ("Ciprofloxacine 500mg",7.50,  50),
            ("Métformine 850mg",    5.10,  70),
        ],
    },
    {
        "email":    "pharmacie.liberte6@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie Liberté 6",
            "adresse":    "45 Rue 10, Liberté 6, Dakar",
            "region":     "Dakar",
            "telephone":  "+221 33 867 23 11",
            "email":      "pharmacieliberte6@gmail.com",
            "latitude":   14.7186,
            "longitude":  -17.4692,
            "is_verified": True,
        },
        "stocks": [
            ("Paracétamol 500mg",      1.80, 300),
            ("Artémether 80mg",        8.50,  90),
            ("Quinine 300mg",          4.50,  60),
            ("Cotrimoxazole 480mg",    3.80, 100),
            ("SRO (Sels réhydratation)", 0.80, 500),
            ("Albendazole 400mg",      2.50, 150),
            ("Loratadine 10mg",        2.70,  80),
            ("Amlodipine 5mg",         5.50,  45),
        ],
    },
    {
        "email":    "pharmacie.centrale.thies@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie Centrale de Thiès",
            "adresse":    "Place de l'Indépendance, Thiès",
            "region":     "Thiès",
            "telephone":  "+221 33 951 08 44",
            "email":      "pharmaciethies@pharmasn.sn",
            "latitude":   14.7910,
            "longitude":  -16.9359,
            "is_verified": True,
        },
        "stocks": [
            ("Doliprane 1000mg",    2.50, 200),
            ("Coartem 80/480mg",   12.00,  55),
            ("Métronidazole 500mg", 3.50,  90),
            ("Doxycycline 100mg",   6.00,  40),
            ("Glibenclamide 5mg",   4.00,  35),
            ("Furosémide 40mg",     2.80,  50),
            ("Fer + Acide Folique", 1.50, 250),
            ("Ventoline 100µg",     6.90,  25),
        ],
    },
    {
        "email":    "pharmacie.elhaj@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie El Hadj",
            "adresse":    "Boulevard Général de Gaulle, Saint-Louis",
            "region":     "Saint-Louis",
            "telephone":  "+221 33 961 34 78",
            "email":      "pharmelhaj@pharmasn.sn",
            "latitude":   16.0179,
            "longitude":  -16.4896,
            "is_verified": False,
        },
        "stocks": [
            ("Amoxicilline 250mg/5ml", 6.50,  60),
            ("Artémether 80mg",        8.50,  70),
            ("Quinine 300mg",          4.50,  80),
            ("SRO (Sels réhydratation)", 0.80, 400),
            ("Zinc 20mg",              1.20, 200),
            ("Mebendazole 100mg",      1.90, 150),
            ("Captopril 25mg",         3.60,  40),
        ],
    },
    {
        "email":    "pharmacie.paix.ziguinchor@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie de la Paix",
            "adresse":    "Quartier Boucotte, Avenue Cheikh Anta Diop, Ziguinchor",
            "region":     "Ziguinchor",
            "telephone":  "+221 33 991 12 56",
            "email":      "pharmpaix.zig@pharmasn.sn",
            "latitude":   12.5681,
            "longitude":  -16.2719,
            "is_verified": False,
        },
        "stocks": [
            ("Doliprane 1000mg",    2.50, 100),
            ("Ibuprofène 400mg",    3.20,  80),
            ("Coartem 80/480mg",   12.00,  35),
            ("Ciprofloxacine 500mg",7.50,  30),
            ("Prednisolone 5mg",    3.00,  45),
            ("Fer + Acide Folique", 1.50, 180),
            ("Oméprazole 20mg",     4.20,  55),
        ],
    },
    {
        "email":    "pharmacie.touba@pharmasn.sn",
        "password": "pharma123",
        "pharmacie": {
            "nom":        "Pharmacie Keur Momar Touba",
            "adresse":    "Avenue Cheikh Ahmadou Bamba, Touba",
            "region":     "Diourbel",
            "telephone":  "+221 33 976 00 21",
            "email":      "pharmtouba@pharmasn.sn",
            "latitude":   14.8553,
            "longitude":  -15.8830,
            "is_verified": True,
        },
        "stocks": [
            ("Paracétamol 500mg",      1.80, 500),
            ("Artémether 80mg",        8.50, 100),
            ("Amoxicilline 500mg",     4.80, 120),
            ("Cotrimoxazole 480mg",    3.80, 200),
            ("SRO (Sels réhydratation)", 0.80, 600),
            ("Albendazole 400mg",      2.50, 250),
            ("Zinc 20mg",              1.20, 300),
            ("Mebendazole 100mg",      1.90, 200),
        ],
    },
]


def seed():
    db = SessionLocal()
    try:
        # ── Admin ──────────────────────────────────────────────────────────────
        if not db.query(User).filter_by(email="admin@pharmasn.sn").first():
            db.add(User(
                email="admin@pharmasn.sn",
                hashed_password=hash_password("admin123"),
                role="admin",
            ))
            print("  Admin créé : admin@pharmasn.sn / admin123")

        # ── Compte test pharmacien ─────────────────────────────────────────────
        if not db.query(User).filter_by(email="test@pharmasn.sn").first():
            test_user = User(
                email="test@pharmasn.sn",
                hashed_password=hash_password("test123"),
                role="pharmacist",
            )
            db.add(test_user)
            db.flush()
            db.add(Pharmacy(
                nom="Pharmacie Test",
                adresse="1 Rue de Test, Dakar",
                region="Dakar",
                telephone="+221 77 000 00 00",
                email="test@pharmasn.sn",
                latitude=14.6928,
                longitude=-17.4467,
                is_verified=True,
                owner_id=test_user.id,
            ))
            print("  Compte test créé : test@pharmasn.sn / test123")

        # ── Catalogue médicaments ─────────────────────────────────────────────
        existing_meds = {m.nom_commercial for m in db.query(MedicamentCatalogue).all()}
        added_meds = 0
        for nom, dci, cat, dosage, forme, prix in CATALOGUE_INITIAL:
            if nom not in existing_meds:
                db.add(MedicamentCatalogue(
                    nom_commercial=nom, dci=dci, categorie=cat,
                    dosage=dosage, forme_pharmaceutique=forme, prix_indicatif=prix,
                ))
                added_meds += 1
        db.flush()
        print(f"  {added_meds} médicament(s) ajouté(s) au catalogue.")

        # ── Catalogue lookup ──────────────────────────────────────────────────
        catalogue_map = {
            m.nom_commercial: m
            for m in db.query(MedicamentCatalogue).all()
        }

        # ── Pharmaciens + Pharmacies + Stocks ─────────────────────────────────
        added_users = 0
        added_pharmacies = 0
        added_stocks = 0

        for entry in PHARMACIENS_DEMO:
            # Compte pharmacien
            user = db.query(User).filter_by(email=entry["email"]).first()
            if not user:
                user = User(
                    email=entry["email"],
                    hashed_password=hash_password(entry["password"]),
                    role="pharmacist",
                )
                db.add(user)
                db.flush()
                added_users += 1

            # Pharmacie liée
            pharma_data = entry["pharmacie"]
            pharmacie = db.query(Pharmacy).filter_by(nom=pharma_data["nom"]).first()
            if not pharmacie:
                pharmacie = Pharmacy(
                    nom=pharma_data["nom"],
                    adresse=pharma_data["adresse"],
                    region=pharma_data["region"],
                    telephone=pharma_data.get("telephone"),
                    email=pharma_data.get("email"),
                    latitude=pharma_data.get("latitude"),
                    longitude=pharma_data.get("longitude"),
                    is_verified=pharma_data.get("is_verified", False),
                    owner_id=user.id,
                )
                db.add(pharmacie)
                db.flush()
                added_pharmacies += 1

            # Stock de la pharmacie
            existing_stock = {
                s.medicament_id
                for s in db.query(PharmacieMedicament).filter_by(pharmacie_id=pharmacie.id).all()
            }
            for nom_med, prix_local, quantite in entry["stocks"]:
                med_catalogue = catalogue_map.get(nom_med)
                med_id = med_catalogue.id if med_catalogue else None
                if med_id not in existing_stock:
                    db.add(PharmacieMedicament(
                        pharmacie_id=pharmacie.id,
                        medicament_id=med_id,
                        prix=prix_local,
                        quantite_stock=quantite,
                        disponible=True,
                    ))
                    added_stocks += 1

        print(f"  {added_users} pharmacien(s) de démo créé(s).")
        print(f"  {added_pharmacies} pharmacie(s) de démo créée(s).")
        print(f"  {added_stocks} entrée(s) de stock ajoutée(s).")

        db.commit()
        print("Seed terminé avec succès.")

    except Exception as exc:
        db.rollback()
        print(f"ERREUR lors du seed : {exc}")
        raise
    finally:
        db.close()


if __name__ == "__main__":
    seed()
