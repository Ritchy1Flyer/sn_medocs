"""initial schema

Revision ID: 0001
Revises:
Create Date: 2026-06-04
"""
from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects.postgresql import UUID, JSONB

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    # users
    op.create_table(
        "users",
        sa.Column("id", UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("email", sa.String(255), nullable=False, unique=True),
        sa.Column("hashed_password", sa.String(255), nullable=False),
        sa.Column("role", sa.String(20), nullable=False, server_default="visitor"),
        sa.Column("is_active", sa.Boolean, server_default=sa.text("true")),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
    )
    op.create_index("ix_users_email", "users", ["email"])

    # pharmacies
    op.create_table(
        "pharmacies",
        sa.Column("id", UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("nom", sa.String(255), nullable=False),
        sa.Column("adresse", sa.String(500), nullable=False),
        sa.Column("telephone", sa.String(50)),
        sa.Column("email", sa.String(255)),
        sa.Column("region", sa.String(100), nullable=False),
        sa.Column("latitude", sa.Numeric(10, 7)),
        sa.Column("longitude", sa.Numeric(10, 7)),
        sa.Column("is_verified", sa.Boolean, server_default=sa.text("false")),
        sa.Column("owner_id", UUID(as_uuid=True), sa.ForeignKey("users.id"), nullable=True),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
    )
    op.create_index("ix_pharmacies_region", "pharmacies", ["region"])

    # horaires
    op.create_table(
        "horaires",
        sa.Column("id", UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("pharmacie_id", UUID(as_uuid=True), sa.ForeignKey("pharmacies.id", ondelete="CASCADE"), nullable=False),
        sa.Column("jour", sa.String(20), nullable=False),
        sa.Column("heure_ouverture", sa.String(5)),
        sa.Column("heure_fermeture", sa.String(5)),
        sa.Column("est_ferme", sa.Boolean, server_default=sa.text("false")),
    )

    # medicaments_catalogue
    op.create_table(
        "medicaments_catalogue",
        sa.Column("id", UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("nom_commercial", sa.String(255), nullable=False),
        sa.Column("dci", sa.String(255), nullable=False),
        sa.Column("categorie", sa.String(100), nullable=False),
        sa.Column("dosage", sa.String(100)),
        sa.Column("forme_pharmaceutique", sa.String(100)),
        sa.Column("prix_indicatif", sa.Numeric(10, 2)),
        sa.Column("description", sa.Text),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
        sa.Column("updated_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
    )
    op.create_index("ix_catalogue_nom", "medicaments_catalogue", ["nom_commercial"])

    # pharmacie_medicaments
    op.create_table(
        "pharmacie_medicaments",
        sa.Column("id", UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("pharmacie_id", UUID(as_uuid=True), sa.ForeignKey("pharmacies.id", ondelete="CASCADE"), nullable=False),
        sa.Column("medicament_id", UUID(as_uuid=True), sa.ForeignKey("medicaments_catalogue.id"), nullable=True),
        sa.Column("nom_commercial", sa.String(255)),
        sa.Column("dci", sa.String(255)),
        sa.Column("categorie", sa.String(100)),
        sa.Column("dosage", sa.String(100)),
        sa.Column("forme_pharmaceutique", sa.String(100)),
        sa.Column("prix", sa.Numeric(10, 2)),
        sa.Column("disponible", sa.Boolean, server_default=sa.text("true")),
        sa.Column("quantite_stock", sa.Integer, server_default=sa.text("0")),
        sa.Column("date_modification", sa.DateTime(timezone=True), server_default=sa.text("now()")),
    )
    op.create_index("ix_pharmaie_meds_pharmacie", "pharmacie_medicaments", ["pharmacie_id"])

    # audit_logs
    op.create_table(
        "audit_logs",
        sa.Column("id", sa.BigInteger, primary_key=True, autoincrement=True),
        sa.Column("user_id", UUID(as_uuid=True), sa.ForeignKey("users.id"), nullable=True),
        sa.Column("action", sa.String(100), nullable=False),
        sa.Column("entity_type", sa.String(50)),
        sa.Column("entity_id", sa.String(100)),
        sa.Column("details", JSONB),
        sa.Column("created_at", sa.DateTime(timezone=True), server_default=sa.text("now()")),
    )


def downgrade() -> None:
    op.drop_table("audit_logs")
    op.drop_table("pharmacie_medicaments")
    op.drop_table("medicaments_catalogue")
    op.drop_table("horaires")
    op.drop_table("pharmacies")
    op.drop_table("users")
