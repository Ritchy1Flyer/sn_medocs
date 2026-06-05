"""
Les modèles SQLAlchemy de l'admin web pointent vers la même base PostgreSQL.
On les re-déclare ici pour que l'admin web soit autonome (pas de dépendance au package backend).
"""
from app.models.user import User
from app.models.pharmacy import Pharmacy, Horaire
from app.models.medicament import MedicamentCatalogue, PharmacieMedicament

__all__ = ["User", "Pharmacy", "Horaire", "MedicamentCatalogue", "PharmacieMedicament"]
