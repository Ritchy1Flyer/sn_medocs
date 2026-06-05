from fastapi import APIRouter, Depends, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User

router = APIRouter()
templates = Jinja2Templates(directory="app/templates")


def _get_admin(request: Request, db: Session):
    user_id = request.session.get("user_id")
    if not user_id:
        return None
    user = db.get(User, user_id)
    if not user or user.role != "admin":
        return None
    return user


@router.get("/", response_class=HTMLResponse)
def dashboard(request: Request, db: Session = Depends(get_db)):
    admin = _get_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    stats = {
        "total_pharmacies": db.query(Pharmacy).count(),
        "pharmacies_verified": db.query(Pharmacy).filter(Pharmacy.is_verified == True).count(),  # noqa: E712
        "pharmacies_pending": db.query(Pharmacy).filter(Pharmacy.is_verified == False).count(),  # noqa: E712
        "total_users": db.query(User).count(),
        "total_catalogue": db.query(MedicamentCatalogue).count(),
        "total_disponibles": db.query(PharmacieMedicament).filter(  # noqa: E712
            PharmacieMedicament.disponible == True
        ).count(),
        "regions": [
            r[0] for r in db.query(Pharmacy.region).distinct().order_by(Pharmacy.region).all()
        ],
    }
    pending_pharmacies = db.query(Pharmacy).filter(Pharmacy.is_verified == False).limit(5).all()  # noqa: E712

    return templates.TemplateResponse(
        "dashboard.html",
        {
            "request": request,
            "admin": admin,
            "stats": stats,
            "pending_pharmacies": pending_pharmacies,
            "active_page": "dashboard",
        },
    )
