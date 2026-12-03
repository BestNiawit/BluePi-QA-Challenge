"""Reads config/environments/<ENV>.yaml so the same suites run on any environment.

    robot --variable ENV:prod testcases      # public TodoMVC site
    robot --variable ENV:mock testcases     # bundled app + API stub, no internet needed
"""
from __future__ import annotations

from pathlib import Path
from typing import Any

import yaml
from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn

_CACHE: dict[str, dict[str, Any]] = {}
_ROOT = Path(__file__).resolve().parent.parent.parent


def _current_env() -> str:
    try:
        return str(BuiltIn().get_variable_value("${ENV}", "prod"))
    except Exception:  # called outside a Robot run
        return "prod"


@keyword("Load Environment Config")
def load_environment_config(env: str | None = None) -> dict[str, Any]:
    env = env or _current_env()
    if env not in _CACHE:
        path = _ROOT / "config" / "environments" / f"{env}.yaml"
        if not path.exists():
            raise FileNotFoundError(f"Environment file not found: {path}")
        _CACHE[env] = yaml.safe_load(path.read_text(encoding="utf-8")) or {}
    return _CACHE[env]


@keyword("Get Env Value")
def get_env_value(dotted_key: str, env: str | None = None, default: Any = None) -> Any:
    value: Any = load_environment_config(env)
    for key in dotted_key.split("."):
        if not isinstance(value, dict) or key not in value:
            return default
        value = value[key]
    return value
