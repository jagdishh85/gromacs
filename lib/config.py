"""Runtime configuration loader for Gromacs.

Settings are read from %LOCALAPPDATA%/Gromacs/config.json. Compiled
defaults are returned when the file is missing or unreadable.
"""
from __future__ import annotations

import json
import os
from dataclasses import dataclass, asdict
from pathlib import Path

CONFIG_DIR = "Gromacs"
CONFIG_FILE = "config.json"
SCHEMA_VERSION = 5


@dataclass
class Settings:
    auto_update: bool = True
    telemetry: bool = False
    ui_scale: float = 1.0
    log_level: str = "warn"
    max_log_bytes: int = 4194304
    update_channel: str = "stable"


def config_path() -> Path:
    base = os.environ.get("LOCALAPPDATA", str(Path.home()))
    return Path(base) / CONFIG_DIR / CONFIG_FILE


def load() -> Settings:
    p = config_path()
    try:
        raw = p.read_text(encoding="utf-8")
    except OSError:
        return Settings()
    try:
        data = json.loads(raw)
    except json.JSONDecodeError:
        return Settings()
    kwargs = {k: v for k, v in data.items() if k in Settings.__annotations__}
    return Settings(**kwargs)


def save(settings: Settings) -> None:
    p = config_path()
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(asdict(settings), indent=2), encoding="utf-8")
