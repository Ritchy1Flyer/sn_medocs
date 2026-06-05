import uuid
from datetime import datetime

from pydantic import BaseModel


class AdminStats(BaseModel):
    total_pharmacies: int
    pharmacies_verified: int
    pharmacies_pending: int
    total_users: int
    total_medicaments_catalogue: int
    total_disponibilites: int
    regions: list[str]


class UserOut(BaseModel):
    id: uuid.UUID
    email: str
    role: str
    is_active: bool
    created_at: datetime
    pharmacy_id: uuid.UUID | None = None

    model_config = {"from_attributes": True}


class UserStatusUpdate(BaseModel):
    is_active: bool
