import uuid
from datetime import datetime

from pydantic import BaseModel


class HoraireIn(BaseModel):
    jour: str
    heure_ouverture: str | None = None
    heure_fermeture: str | None = None
    est_ferme: bool = False


class HoraireOut(HoraireIn):
    id: uuid.UUID

    model_config = {"from_attributes": True}


class PharmacyCreate(BaseModel):
    nom: str
    adresse: str
    telephone: str | None = None
    email: str | None = None
    region: str
    latitude: float | None = None
    longitude: float | None = None


class PharmacyUpdate(BaseModel):
    nom: str | None = None
    adresse: str | None = None
    telephone: str | None = None
    email: str | None = None
    region: str | None = None
    latitude: float | None = None
    longitude: float | None = None


class PharmacyOut(BaseModel):
    id: uuid.UUID
    nom: str
    adresse: str
    telephone: str | None
    email: str | None
    region: str
    latitude: float | None
    longitude: float | None
    is_verified: bool
    owner_id: uuid.UUID | None
    horaires: list[HoraireOut] = []
    created_at: datetime
    updated_at: datetime

    model_config = {"from_attributes": True}
