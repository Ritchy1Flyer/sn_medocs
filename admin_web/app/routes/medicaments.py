import io
import uuid

import pandas as pd
from fastapi import APIRouter, Depends, File, Form, Request, UploadFile
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.templating import Jinja2Templates
from sqlalchemy.orm import Session

from app.core.database import get_db
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament
from app.models.pharmacy import Pharmacy
from app.models.user import User

router = APIRouter(prefix="/medicaments")
templates = Jinja2Templates(directory="app/templates")


def _require_admin(request: Request, db: Session):
    user_id = request.session.get("user_id")
    if not user_id:
        return None
    user = db.get(User, user_id)
    return user if (user and user.role == "admin") else None


@router.get("", response_class=HTMLResponse)
def list_catalogue(request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    catalogue = db.query(MedicamentCatalogue).order_by(MedicamentCatalogue.nom_commercial).all()
    return templates.TemplateResponse(
        "medicaments.html",
        {"request": request, "admin": admin, "catalogue": catalogue, "active_page": "medicaments"},
    )


@router.post("/add")
def add_medicament(
    request: Request,
    nom_commercial: str = Form(...),
    dci: str = Form(...),
    categorie: str = Form(...),
    dosage: str = Form(""),
    forme_pharmaceutique: str = Form(""),
    prix_indicatif: float | None = Form(None),
    db: Session = Depends(get_db),
):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    med = MedicamentCatalogue(
        nom_commercial=nom_commercial,
        dci=dci,
        categorie=categorie,
        dosage=dosage or None,
        forme_pharmaceutique=forme_pharmaceutique or None,
        prix_indicatif=prix_indicatif,
    )
    db.add(med)
    db.commit()
    return RedirectResponse("/medicaments", status_code=302)


@router.post("/{med_id}/toggle")
def toggle_disponible(med_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    med = db.get(PharmacieMedicament, med_id)
    if med:
        med.disponible = not med.disponible
        db.commit()
        return RedirectResponse(f"/pharmacies/{med.pharmacie_id}", status_code=302)
    return RedirectResponse("/pharmacies", status_code=302)


@router.post("/{med_id}/delete")
def delete_medicament(med_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    med = db.get(MedicamentCatalogue, med_id)
    if med:
        db.delete(med)
        db.commit()
    return RedirectResponse("/medicaments", status_code=302)


# ── Import CSV par pharmacie ──────────────────────────────────────────────────

@router.get("/import/{pharmacy_id}", response_class=HTMLResponse)
def import_page(pharmacy_id: uuid.UUID, request: Request, db: Session = Depends(get_db)):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    pharmacy = db.get(Pharmacy, pharmacy_id)
    return templates.TemplateResponse(
        "csv_import.html",
        {"request": request, "admin": admin, "pharmacy": pharmacy, "result": None},
    )


@router.post("/import/{pharmacy_id}")
async def do_import(
    pharmacy_id: uuid.UUID,
    request: Request,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
):
    admin = _require_admin(request, db)
    if not admin:
        return RedirectResponse("/login", status_code=302)

    pharmacy = db.get(Pharmacy, pharmacy_id)
    result = {"errors": [], "imported": 0, "skipped": 0, "total": 0}

    if not file.filename or not file.filename.endswith(".csv"):
        result["errors"].append("Le fichier doit être au format .csv")
    else:
        content = await file.read()
        try:
            df = pd.read_csv(io.BytesIO(content), sep=None, engine="python", dtype=str)
            df.columns = [c.strip().lower() for c in df.columns]
            result["total"] = len(df)

            col_nom = next((c for c in df.columns if c in ("nom_commercial", "nom", "name", "medicament")), None)
            if not col_nom:
                result["errors"].append("Colonne 'nom_commercial' (ou 'nom') introuvable")
            else:
                for _, row in df.iterrows():
                    nom = str(row.get(col_nom, "")).strip()
                    if not nom:
                        result["skipped"] += 1
                        continue
                    try:
                        med_data = {"pharmacie_id": pharmacy_id, "nom_commercial": nom}
                        for src, dest in [
                            ("dci", "dci"), ("categorie", "categorie"),
                            ("dosage", "dosage"), ("forme_pharmaceutique", "forme_pharmaceutique"),
                        ]:
                            if src in df.columns:
                                val = str(row.get(src, "")).strip()
                                if val:
                                    med_data[dest] = val
                        if "prix" in df.columns:
                            try:
                                med_data["prix"] = float(str(row.get("prix", "")).replace(",", "."))
                            except ValueError:
                                pass
                        if "disponible" in df.columns:
                            val = str(row.get("disponible", "true")).strip().lower()
                            med_data["disponible"] = val in ("1", "true", "oui", "yes")
                        db.add(PharmacieMedicament(**med_data))
                        result["imported"] += 1
                    except Exception as e:
                        result["errors"].append(str(e))
                        result["skipped"] += 1

                db.commit()
        except Exception as e:
            result["errors"].append(f"Erreur lecture CSV : {e}")

    return templates.TemplateResponse(
        "csv_import.html",
        {"request": request, "admin": admin, "pharmacy": pharmacy, "result": result},
    )
