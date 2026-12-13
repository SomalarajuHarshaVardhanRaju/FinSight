"""Role-based access. Demo headers are restricted in protected-demo / Vercel deployments."""
from __future__ import annotations

import hmac
import os
from dataclasses import dataclass

from fastapi import Header, HTTPException

from .. import config

ROLES = {"analyst", "senior", "auditor", "admin"}
DEMO_ROLES = ["analyst", "senior", "auditor"]
ALL_ROLES = ["analyst", "senior", "auditor", "admin"]

CAN = {
    "upload": {"analyst", "senior", "admin"},
    "override": {"analyst", "senior", "admin"},
    "reveal": {"analyst", "senior", "admin"},
    "create_case": {"analyst", "senior", "admin"},
    "view_audit": {"senior", "auditor", "admin"},
    "promote_global": {"senior", "admin"},
}


def allowed_roles() -> list[str]:
    return list(DEMO_ROLES if config.PROTECTED_DEMO else ALL_ROLES)


@dataclass
class User:
    name: str
    role: str


def current_user(
    x_user: str = Header(default="analyst.demo"),
    x_role: str = Header(default="analyst"),
    x_admin_key: str | None = Header(default=None),
) -> User:
    role = x_role.lower()
    if role not in ROLES:
        raise HTTPException(400, f"unknown role {x_role!r}")
    if config.PROTECTED_DEMO and role == "admin":
        configured_key = os.environ.get("FINSIGHT_ADMIN_KEY", "")
        if not configured_key or not x_admin_key or not hmac.compare_digest(x_admin_key, configured_key):
            raise HTTPException(403, "admin role is disabled in protected demo mode")
    return User(x_user, role)


def require(user: User, action: str) -> None:
    if user.role not in CAN[action]:
        raise HTTPException(403, f"role '{user.role}' cannot {action.replace('_', ' ')}")
