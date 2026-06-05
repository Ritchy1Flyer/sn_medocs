import uuid
from datetime import datetime, timezone

from sqlalchemy import Boolean, DateTime, ForeignKey, Integer, Numeric, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class MedicamentCatalogue(Base):
    """Catalogue global géré par l'admin. Chaque pharmacie peut y puiser."""

    __tablename__ = "medicaments_catalogue"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    nom_commercial: Mapped[str] = mapped_column(String(255), nullable=False, index=True)
    dci: Mapped[str] = mapped_column(String(255), nullable=False)
    categorie: Mapped[str] = mapped_column(String(100), nullable=False, index=True)
    dosage: Mapped[str | None] = mapped_column(String(100))
    forme_pharmaceutique: Mapped[str | None] = mapped_column(String(100))
    prix_indicatif: Mapped[float | None] = mapped_column(Numeric(10, 2))
    description: Mapped[str | None] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc)
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    pharmacie_medicaments: Mapped[list["PharmacieMedicament"]] = relationship(
        "PharmacieMedicament", back_populates="medicament_catalogue"
    )


class PharmacieMedicament(Base):
    """
    Stock propre de chaque pharmacie.
    Peut référencer le catalogue global (medicament_id) ou être un médicament
    local non encore dans le catalogue (medicament_id = NULL).
    """

    __tablename__ = "pharmacie_medicaments"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    pharmacie_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("pharmacies.id", ondelete="CASCADE"), nullable=False, index=True
    )
    medicament_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True), ForeignKey("medicaments_catalogue.id"), nullable=True
    )
    # Champs locaux (surchargent le catalogue si renseignés)
    nom_commercial: Mapped[str | None] = mapped_column(String(255))
    dci: Mapped[str | None] = mapped_column(String(255))
    categorie: Mapped[str | None] = mapped_column(String(100))
    dosage: Mapped[str | None] = mapped_column(String(100))
    forme_pharmaceutique: Mapped[str | None] = mapped_column(String(100))
    prix: Mapped[float | None] = mapped_column(Numeric(10, 2))
    disponible: Mapped[bool] = mapped_column(Boolean, default=True)
    quantite_stock: Mapped[int] = mapped_column(Integer, default=0)
    date_modification: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    pharmacie: Mapped["Pharmacy"] = relationship(  # noqa: F821
        "Pharmacy", back_populates="medicaments"
    )
    medicament_catalogue: Mapped["MedicamentCatalogue | None"] = relationship(
        "MedicamentCatalogue", back_populates="pharmacie_medicaments"
    )

    @property
    def nom_effectif(self) -> str:
        return self.nom_commercial or (
            self.medicament_catalogue.nom_commercial if self.medicament_catalogue else ""
        )

    @property
    def categorie_effective(self) -> str:
        return self.categorie or (
            self.medicament_catalogue.categorie if self.medicament_catalogue else ""
        )
