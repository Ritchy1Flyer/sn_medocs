import uuid

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from app.api.v1.deps import get_current_user, require_pharmacist
from app.core.database import get_db
from app.models.pharmacy import Horaire, Pharmacy
from app.models.user import User
from app.schemas.pharmacy import HoraireIn, PharmacyCreate, PharmacyOut, PharmacyUpdate

router = APIRouter(prefix="/pharmacies", tags=["pharmacies"])


@router.get("", response_model=list[PharmacyOut])
def list_pharmacies(
    region: str | None = Query(None),
    verified_only: bool = Query(False),
    db: Session = Depends(get_db),
):
    q = db.query(Pharmacy)
    if region:
        q = q.filter(Pharmacy.region.ilike(f"%{region}%"))
    if verified_only:
        q = q.filter(Pharmacy.is_verified == True)  # noqa: E712
    return q.order_by(Pharmacy.nom).all()


@router.get("/{pharmacy_id}", response_model=PharmacyOut)
def get_pharmacy(pharmacy_id: uuid.UUID, db: Session = Depends(get_db)):
    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        raise HTTPException(404, "Pharmacie introuvable")
    return p


@router.post("", response_model=PharmacyOut, status_code=201)
def create_pharmacy(
    body: PharmacyCreate,
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    p = Pharmacy(**body.model_dump(), owner_id=current_user.id)
    db.add(p)
    db.commit()
    db.refresh(p)
    return p


@router.put("/{pharmacy_id}", response_model=PharmacyOut)
def update_pharmacy(
    pharmacy_id: uuid.UUID,
    body: PharmacyUpdate,
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        raise HTTPException(404, "Pharmacie introuvable")
    if current_user.role != "admin" and p.owner_id != current_user.id:
        raise HTTPException(403, "Accès refusé")

    for field, value in body.model_dump(exclude_none=True).items():
        setattr(p, field, value)
    db.commit()
    db.refresh(p)
    return p


@router.put("/{pharmacy_id}/horaires", response_model=PharmacyOut)
def update_horaires(
    pharmacy_id: uuid.UUID,
    horaires: list[HoraireIn],
    current_user: User = Depends(require_pharmacist),
    db: Session = Depends(get_db),
):
    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        raise HTTPException(404, "Pharmacie introuvable")
    if current_user.role != "admin" and p.owner_id != current_user.id:
        raise HTTPException(403, "Accès refusé")

    db.query(Horaire).filter(Horaire.pharmacie_id == pharmacy_id).delete()
    for h in horaires:
        db.add(Horaire(pharmacie_id=pharmacy_id, **h.model_dump()))
    db.commit()
    db.refresh(p)
    return p
