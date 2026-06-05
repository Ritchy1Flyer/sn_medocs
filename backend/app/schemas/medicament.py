import uuid
from datetime import datetime

from pydantic import BaseModel


class MedicamentCatalogueCreate(BaseModel):
    nom_commercial: str
    dci: str
    categorie: str
    dosage: str | None = None
    forme_pharmaceutique: str | None = None
    prix_indicatif: float | None = None
    description: str | None = None


class MedicamentCatalogueOut(MedicamentCatalogueCreate):
    id: uuid.UUID
    created_at: datetime

    model_config = {"from_attributes": True}


class PharmacieMedicamentCreate(BaseModel):
    medicament_id: uuid.UUID | None = None  # référence catalogue optionnelle
    nom_commercial: str | None = None
    dci: str | None = None
    categorie: str | None = None
    dosage: str | None = None
    forme_pharmaceutique: str | None = None
    prix: float | None = None
    disponible: bool = True
    quantite_stock: int = 0


class PharmacieMedicamentUpdate(BaseModel):
    disponible: bool | None = None
    quantite_stock: int | None = None
    prix: float | None = None
    nom_commercial: str | None = None
    dci: str | None = None
    categorie: str | None = None
    dosage: str | None = None
    forme_pharmaceutique: str | None = None


class PharmacieMedicamentOut(BaseModel):
    id: uuid.UUID
    pharmacie_id: uuid.UUID
    medicament_id: uuid.UUID | None
    nom_commercial: str | None
    dci: str | None
    categorie: str | None
    dosage: str | None
    forme_pharmaceutique: str | None
    prix: float | None
    disponible: bool
    quantite_stock: int
    date_modification: datetime
    # Champs calculés à partir du catalogue si disponible
    nom_effectif: str
    categorie_effective: str

    model_config = {"from_attributes": True}


class CSVImportResult(BaseModel):
    total: int
    imported: int
    skipped: int
    errors: list[str]
    preview: list[dict] | None = None
