import uuid
from datetime import datetime, timezone

from sqlalchemy import Boolean, DateTime, ForeignKey, Numeric, String, Time
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base


class Pharmacy(Base):
    __tablename__ = "pharmacies"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    nom: Mapped[str] = mapped_column(String(255), nullable=False)
    adresse: Mapped[str] = mapped_column(String(500), nullable=False)
    telephone: Mapped[str | None] = mapped_column(String(50))
    email: Mapped[str | None] = mapped_column(String(255))
    region: Mapped[str] = mapped_column(String(100), nullable=False, index=True)
    latitude: Mapped[float | None] = mapped_column(Numeric(10, 7))
    longitude: Mapped[float | None] = mapped_column(Numeric(10, 7))
    is_verified: Mapped[bool] = mapped_column(Boolean, default=False)
    owner_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id"), nullable=True
    )
    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc)
    )
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda: datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc),
    )

    owner: Mapped["User"] = relationship("User", back_populates="pharmacy")  # noqa: F821
    horaires: Mapped[list["Horaire"]] = relationship(
        "Horaire", back_populates="pharmacie", cascade="all, delete-orphan"
    )
    medicaments: Mapped[list["PharmacieMedicament"]] = relationship(  # noqa: F821
        "PharmacieMedicament", back_populates="pharmacie", cascade="all, delete-orphan"
    )


class Horaire(Base):
    __tablename__ = "horaires"

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), primary_key=True, default=uuid.uuid4
    )
    pharmacie_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("pharmacies.id", ondelete="CASCADE"), nullable=False
    )
    # 'Lundi' | 'Mardi' | 'Mercredi' | 'Jeudi' | 'Vendredi' | 'Samedi' | 'Dimanche'
    jour: Mapped[str] = mapped_column(String(20), nullable=False)
    heure_ouverture: Mapped[str | None] = mapped_column(String(5))  # "08:00"
    heure_fermeture: Mapped[str | None] = mapped_column(String(5))  # "20:00"
    est_ferme: Mapped[bool] = mapped_column(Boolean, default=False)

    pharmacie: Mapped["Pharmacy"] = relationship("Pharmacy", back_populates="horaires")
