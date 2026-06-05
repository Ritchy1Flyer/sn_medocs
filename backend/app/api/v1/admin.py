import uuid

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from app.api.v1.deps import require_admin
from app.core.database import get_db
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User
from app.schemas.admin import AdminStats, UserOut, UserStatusUpdate
from app.schemas.medicament import MedicamentCatalogueCreate, MedicamentCatalogueOut

router = APIRouter(prefix="/admin", tags=["admin"])


@router.get("/stats", response_model=AdminStats)
def get_stats(
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    total_pharmacies = db.query(Pharmacy).count()
    verified = db.query(Pharmacy).filter(Pharmacy.is_verified == True).count()  # noqa: E712
    total_users = db.query(User).count()
    total_catalogue = db.query(MedicamentCatalogue).count()
    total_dispos = db.query(PharmacieMedicament).filter(
        PharmacieMedicament.disponible == True  # noqa: E712
    ).count()
    regions = [r[0] for r in db.query(Pharmacy.region).distinct().order_by(Pharmacy.region).all()]

    return AdminStats(
        total_pharmacies=total_pharmacies,
        pharmacies_verified=verified,
        pharmacies_pending=total_pharmacies - verified,
        total_users=total_users,
        total_medicaments_catalogue=total_catalogue,
        total_disponibilites=total_dispos,
        regions=regions,
    )


@router.get("/pharmacies", response_model=list)
def list_all_pharmacies(
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    return db.query(Pharmacy).order_by(Pharmacy.is_verified, Pharmacy.nom).all()


@router.put("/pharmacies/{pharmacy_id}/verify")
def toggle_verification(
    pharmacy_id: uuid.UUID,
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        raise HTTPException(404, "Pharmacie introuvable")
    p.is_verified = not p.is_verified
    db.commit()
    return {"id": str(p.id), "is_verified": p.is_verified}


@router.get("/users", response_model=list[UserOut])
def list_users(
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    users = db.query(User).order_by(User.created_at.desc()).all()
    result = []
    for u in users:
        pharmacy_id = u.pharmacy.id if u.pharmacy else None
        result.append(UserOut(
            id=u.id,
            email=u.email,
            role=u.role,
            is_active=u.is_active,
            created_at=u.created_at,
            pharmacy_id=pharmacy_id,
        ))
    return result


@router.put("/users/{user_id}/status")
def update_user_status(
    user_id: uuid.UUID,
    body: UserStatusUpdate,
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    u = db.get(User, user_id)
    if not u:
        raise HTTPException(404, "Utilisateur introuvable")
    u.is_active = body.is_active
    db.commit()
    return {"id": str(u.id), "is_active": u.is_active}


# ── Gestion catalogue global ──────────────────────────────────────────────────

@router.get("/catalogue", response_model=list[MedicamentCatalogueOut])
def admin_get_catalogue(
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    return db.query(MedicamentCatalogue).order_by(MedicamentCatalogue.nom_commercial).all()


@router.post("/catalogue", response_model=MedicamentCatalogueOut, status_code=201)
def admin_add_catalogue(
    body: MedicamentCatalogueCreate,
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    med = MedicamentCatalogue(**body.model_dump())
    db.add(med)
    db.commit()
    db.refresh(med)
    return med


@router.put("/catalogue/{med_id}", response_model=MedicamentCatalogueOut)
def admin_update_catalogue(
    med_id: uuid.UUID,
    body: MedicamentCatalogueCreate,
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    med = db.get(MedicamentCatalogue, med_id)
    if not med:
        raise HTTPException(404, "Médicament introuvable")
    for field, value in body.model_dump(exclude_none=True).items():
        setattr(med, field, value)
    db.commit()
    db.refresh(med)
    return med


@router.delete("/catalogue/{med_id}", status_code=204)
def admin_delete_catalogue(
    med_id: uuid.UUID,
    _: User = Depends(require_admin),
    db: Session = Depends(get_db),
):
    med = db.get(MedicamentCatalogue, med_id)
    if not med:
        raise HTTPException(404, "Médicament introuvable")
    db.delete(med)
    db.commit()
