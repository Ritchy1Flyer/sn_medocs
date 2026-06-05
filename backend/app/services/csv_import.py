"""
Import CSV de médicaments pour une pharmacie.

Format attendu (en-têtes flexibles) :
  nom_commercial, dci, categorie, dosage, forme_pharmaceutique, prix, disponible, quantite_stock

Les colonnes manquantes sont ignorées. Les lignes sans nom_commercial sont ignorées.
"""
import io
import uuid

import pandas as pd
from sqlalchemy.orm import Session

from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.schemas.medicament import CSVImportResult

# Mapping flexible des noms de colonnes CSV → champs du modèle
COLUMN_ALIASES: dict[str, list[str]] = {
    "nom_commercial": ["nom_commercial", "nom", "name", "medicament", "médicament"],
    "dci": ["dci", "principe_actif", "molecule", "molécule"],
    "categorie": ["categorie", "catégorie", "category", "classe"],
    "dosage": ["dosage", "dose", "concentration"],
    "forme_pharmaceutique": ["forme_pharmaceutique", "forme", "form"],
    "prix": ["prix", "price", "tarif"],
    "disponible": ["disponible", "available", "en_stock", "stock"],
    "quantite_stock": ["quantite_stock", "quantite", "quantity", "qte"],
}


def _resolve_columns(df: pd.DataFrame) -> dict[str, str]:
    """Retourne un mapping col_modele → col_csv pour les colonnes trouvées."""
    df_cols_lower = {c.lower().strip(): c for c in df.columns}
    resolved = {}
    for field, aliases in COLUMN_ALIASES.items():
        for alias in aliases:
            if alias in df_cols_lower:
                resolved[field] = df_cols_lower[alias]
                break
    return resolved


def import_medicaments_csv(
    content: bytes,
    pharmacie_id: uuid.UUID,
    db: Session,
    preview_only: bool = False,
) -> CSVImportResult:
    errors: list[str] = []
    imported = 0
    skipped = 0
    preview: list[dict] | None = None

    try:
        df = pd.read_csv(io.BytesIO(content), sep=None, engine="python", dtype=str)
        df.columns = [c.strip() for c in df.columns]
    except Exception as e:
        return CSVImportResult(total=0, imported=0, skipped=0, errors=[f"Impossible de lire le CSV : {e}"])

    col_map = _resolve_columns(df)
    if "nom_commercial" not in col_map:
        return CSVImportResult(
            total=0, imported=0, skipped=0,
            errors=["Colonne obligatoire manquante : 'nom_commercial' (ou 'nom', 'name')"]
        )

    total = len(df)

    if preview_only:
        preview = df.head(10).fillna("").to_dict(orient="records")
        return CSVImportResult(total=total, imported=0, skipped=0, errors=[], preview=preview)

    for idx, row in df.iterrows():
        nom = str(row.get(col_map["nom_commercial"], "")).strip()
        if not nom:
            skipped += 1
            continue

        try:
            med_data: dict = {"pharmacie_id": pharmacie_id, "nom_commercial": nom}

            for field in ("dci", "categorie", "dosage", "forme_pharmaceutique"):
                if field in col_map:
                    val = str(row.get(col_map[field], "")).strip()
                    if val:
                        med_data[field] = val

            if "prix" in col_map:
                try:
                    med_data["prix"] = float(str(row.get(col_map["prix"], "")).replace(",", "."))
                except ValueError:
                    pass

            if "disponible" in col_map:
                val = str(row.get(col_map["disponible"], "true")).strip().lower()
                med_data["disponible"] = val in ("1", "true", "oui", "yes", "vrai")

            if "quantite_stock" in col_map:
                try:
                    med_data["quantite_stock"] = int(str(row.get(col_map["quantite_stock"], 0)))
                except ValueError:
                    pass

            # Tenter de lier au catalogue global par nom exact
            catalogue_entry = (
                db.query(MedicamentCatalogue)
                .filter(MedicamentCatalogue.nom_commercial.ilike(nom))
                .first()
            )
            if catalogue_entry:
                med_data["medicament_id"] = catalogue_entry.id

            db.add(PharmacieMedicament(**med_data))
            imported += 1

        except Exception as e:
            errors.append(f"Ligne {idx + 2} : {e}")
            skipped += 1

    if imported > 0:
        try:
            db.commit()
        except Exception as e:
            db.rollback()
            return CSVImportResult(
                total=total, imported=0, skipped=total,
                errors=[f"Erreur lors de l'enregistrement : {e}"]
            )

    return CSVImportResult(total=total, imported=imported, skipped=skipped, errors=errors)
