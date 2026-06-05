import uuid

from fastapi import APIRouter, Depends, Request
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.user import User

router = APIRouter(prefix="/users")
templates = Jinja2Templates(directory="app/templates")


def _require_admin(request: Request, db: Session):
    user_id = request.session.get("user_id")
    if not user_id:
        return None
    user = db.get(User, user_id)
    return user if (user and user.role == "admin") else None


@router.get("", response_class=HTMLResponse)
def list_users(request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    users = db.query(User).order_by(User.created_at.desc()).all()
    return templates.TemplateResponse(
        "users.html",
        {"request": request, "admin": admin, "users": users, "active_page": "users"},
    )


@router.post("/{user_id}/toggle-status")
def toggle_user_status(user_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    user = db.get(User, user_id)
    if user and user.id != admin.id:  # on ne peut pas se désactiver soi-même
        user.is_active = not user.is_active
        db.commit()
    return RedirectResponse("/users", status_code=302)
