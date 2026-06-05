from fastapi import Depends, HTTPException, Request
from fastapi.responses import RedirectResponse
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.core.security import verify_password


def get_current_admin(request: Request, db: Session = Depends(get_db)):
    """Vérifie la session cookie et retourne l'utilisateur admin."""
    from app.models.user import User

    user_id = request.session.get("user_id")
    if not user_id:
        raise HTTPException(status_code=302, headers={"Location": "/login"})

    user = db.get(User, user_id)
    if not user or user.role != "admin" or not user.is_active:
        request.session.clear()
        raise HTTPException(status_code=302, headers={"Location": "/login"})
    return user


def require_admin_redirect(request: Request, db: Session = Depends(get_db)):
    """Comme get_current_admin mais redirige proprement vers /login."""
    from app.models.user import User

    user_id = request.session.get("user_id")
    if not user_id:
        return None

    user = db.get(User, user_id)
    if not user or user.role != "admin" or not user.is_active:
        request.session.clear()
        return None
    return user
