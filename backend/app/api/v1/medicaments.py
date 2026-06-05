import uuid

from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile
from sqlalchemy.orm import Session

from app.api.v1.deps import get_current_user, require_pharmacist
from app.core.database import get_db
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User
from app.schemas.medicament import (
    CSVImportResult,
    MedicamentCatalogueOut,
    PharmacieMedicamentCreate,
    PharmacieMedicamentOut,
    PharmacieMedicamentUpdate,
)
from app.services.csv_import import import_medicaments_csv

router = APIRouter(tags=["medicaments"])


# ── Catalogue global (lecture publique) ──────────────────────────────────────

@router.get("/catalogue", response_model=list[MedicamentCatalogueOut])
def get_catalogue(
    q: str | None = Query(None),
    categorie: str | None = Query(None),
    db: Session = Depends(get_db),
):
    query = db.query(MedicamentCatalogue)
    if q:
        query = query.filter(
            MedicamentCatalogue.nom_commercial.ilike(f"%{q}%")
            | MedicamentCatalogue.dci.ilike(f"%{q}%")
        )
    if categorie:
        query = query.filter(MedicamentCatalogue.categorie.ilike(f"%{categorie}%"))
    return query.order_by(MedicamentCatalogue.nom_commercial).all()


# ── Stock par pharmacie ───────────────────────────────────────────────────────

@router.get("/pharmacies/{pharmacy_id}/medicaments", response_model=list[PharmacieMedicamentOut])
def list_pharmacy_medicaments(
    pharmacy_id: uuid.UUID,
    disponible: bool | None = Query(None),
    db: Session = Depends(get_db),
):
    q = db.query(PharmacieMedicament).filter(
        PharmacieMedicament.pharmacie_id == pharmacy_id
    )
    if disponible is not None:
        q = q.filter(PharmacieMedicament.disponible == disponible)
    return q.all()


@router.post(
    "/pharmacies/{pharmacy_id}/medicaments",
    response_model=PharmacieMedicamentOut,
    status_code=201,
)
def add_pharmacy_medicament(
    pharmacy_id: uuid.UUID,
    body: PharmacieMedicamentCreate,
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    _check_pharmacy_access(pharmacy_id, current_user, db)
    med = PharmacieMedicament(pharmacie_id=pharmacy_id, **body.model_dump())
    db.add(med)
    db.commit()
    db.refresh(med)
    return med


@router.put(
    "/pharmacies/{pharmacy_id}/medicaments/{med_id}",
    response_model=PharmacieMedicamentOut,
)
def update_pharmacy_medicament(
    pharmacy_id: uuid.UUID,
    med_id: uuid.UUID,
    body: PharmacieMedicamentUpdate,
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    _check_pharmacy_access(pharmacy_id, current_user, db)
    med = db.get(PharmacieMedicament, med_id)
    if not med or med.pharmacie_id != pharmacy_id:
        raise HTTPException(404, "Médicament introuvable")
    for field, value in body.model_dump(exclude_none=True).items():
        setattr(med, field, value)
    db.commit()
    db.refresh(med)
    return med


@router.delete("/pharmacies/{pharmacy_id}/medicaments/{med_id}", status_code=204)
def delete_pharmacy_medicament(
    pharmacy_id: uuid.UUID,
    med_id: uuid.UUID,
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    _check_pharmacy_access(pharmacy_id, current_user, db)
    med = db.get(PharmacieMedicament, med_id)
    if not med or med.pharmacie_id != pharmacy_id:
        raise HTTPException(404, "Médicament introuvable")
    db.delete(med)
    db.commit()


@router.post(
    "/pharmacies/{pharmacy_id}/medicaments/import-csv",
    response_model=CSVImportResult,
)
async def import_csv(
    pharmacy_id: uuid.UUID,
    file: UploadFile = File(...),
    preview_only: bool = Query(False, description="Si True, retourne un aperçu sans importer"),
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    _check_pharmacy_access(pharmacy_id, current_user, db)
    if not file.filename or not file.filename.endswith(".csv"):
        raise HTTPException(400, "Le fichier doit être au format CSV")

    content = await file.read()
    return import_medicaments_csv(
        content=content,
        pharmacie_id=pharmacy_id,
        db=db,
        preview_only=preview_only,
    )


# ── Recherche multi-pharmacies ────────────────────────────────────────────────

@router.get("/search")
def search_medicaments(
    q: str = Query(..., min_length=2),
    region: str | None = Query(None),
    db: Session = Depends(get_db),
):
    """Retourne les pharmacies qui ont le médicament recherché en stock."""
    meds = (
        db.query(PharmacieMedicament)
        .join(PharmacieMedicament.pharmacie)
        .outerjoin(PharmacieMedicament.medicament_catalogue)
        .filter(PharmacieMedicament.disponible == True)  # noqa: E712
        .filter(
            PharmacieMedicament.nom_commercial.ilike(f"%{q}%")
            | PharmacieMedicament.dci.ilike(f"%{q}%")
            | MedicamentCatalogue.nom_commercial.ilike(f"%{q}%")
            | MedicamentCatalogue.dci.ilike(f"%{q}%")
        )
    )
    if region:
        meds = meds.filter(Pharmacy.region.ilike(f"%{region}%"))

    results = []
    seen_pharmacies: dict = {}
    for med in meds.all():
        pid = str(med.pharmacie_id)
        if pid not in seen_pharmacies:
            seen_pharmacies[pid] = {
                "pharmacie_id": pid,
                "pharmacie_nom": med.pharmacie.nom,
                "pharmacie_adresse": med.pharmacie.adresse,
                "pharmacie_region": med.pharmacie.region,
                "pharmacie_telephone": med.pharmacie.telephone,
                "latitude": float(med.pharmacie.latitude) if med.pharmacie.latitude else None,
                "longitude": float(med.pharmacie.longitude) if med.pharmacie.longitude else None,
                "is_verified": med.pharmacie.is_verified,
                "medicaments": [],
            }
        seen_pharmacies[pid]["medicaments"].append(
            {
                "id": str(med.id),
                "nom": med.nom_effectif,
                "categorie": med.categorie_effective,
                "prix": float(med.prix) if med.prix else None,
                "disponible": med.disponible,
            }
        )
    return list(seen_pharmacies.values())


# ── Helper ────────────────────────────────────────────────────────────────────

def _check_pharmacy_access(pharmacy_id: uuid.UUID, user: User, db: Session):
    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        raise HTTPException(404, "Pharmacie introuvable")
    if user.role != "admin" and p.owner_id != user.id:
        raise HTTPException(403, "Accès refusé à cette pharmacie")
