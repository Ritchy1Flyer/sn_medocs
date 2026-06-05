import uuid

from fastapi import APIRouter, Depends, Form, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.medicament import PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User

router = APIRouter(prefix="/pharmacies")
templates = Jinja2Templates(directory="app/templates")


def _require_admin(request: Request, db: Session):
    user_id = request.session.get("user_id")
    if not user_id:
        return None
    user = db.get(User, user_id)
    return user if (user and user.role == "admin") else None


@router.get("", response_class=HTMLResponse)
def list_pharmacies(request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    pharmacies = db.query(Pharmacy).order_by(Pharmacy.is_verified, Pharmacy.nom).all()
    return templates.TemplateResponse(
        "pharmacies.html",
        {"request": request, "admin": admin, "pharmacies": pharmacies, "active_page": "pharmacies"},
    )


@router.post("/{pharmacy_id}/verify")
def toggle_verify(pharmacy_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    p = db.get(Pharmacy, pharmacy_id)
    if p:
        p.is_verified = not p.is_verified
        db.commit()
    return RedirectResponse("/pharmacies", status_code=302)


@router.get("/{pharmacy_id}", response_class=HTMLResponse)
def pharmacy_detail(pharmacy_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    p = db.get(Pharmacy, pharmacy_id)
    if not p:
        return RedirectResponse("/pharmacies", status_code=302)

    medicaments = (
        db.query(PharmacieMedicament)
        .filter(PharmacieMedicament.pharmacie_id == pharmacy_id)
        .order_by(PharmacieMedicament.nom_commercial)
        .all()
    )
    return templates.TemplateResponse(
        "pharmacy_detail.html",
        {
            "request": request,
            "admin": admin,
            "pharmacy": p,
            "medicaments": medicaments,
            "active_page": "pharmacies",
        },
    )
