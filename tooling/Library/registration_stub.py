"""A stand-in for https://qa-register.com/api/*.

The real endpoints in the challenge are not reachable, so this stub encodes
the business rules I assumed in Part 1. It exists so the Part 1 API test
cases can be executed today, and so the team can argue about the rules in
code rather than in a meeting. Every assumption is listed in README.md.

Run standalone:  python tooling/Library/registration_stub.py   (127.0.0.1:5055)
From Robot:      Library    tooling/Library/registration_stub.py  ->  Start Registration Stub
"""
from __future__ import annotations

import re
import secrets
import time
from dataclasses import dataclass, field
from datetime import date

from flask import Flask, jsonify, request

OTP_TTL_SECONDS = 300
OTP_MAX_ATTEMPTS = 5
OTP_RESEND_COOLDOWN_SECONDS = 60
MIN_AGE = 20

# --- Fake external systems (DOPA for ID cards, bank lookup) ------------------
# Each person: citizen_id -> (laser_code, first, last, birth_date_be "DD/MM/YYYY")
DOPA = {
    "1101700230708": ("JT1234567890", "สมชาย", "ใจดี", "15/06/2535"),
    "3100600000013": ("ME0987654321", "สมหญิง", "รักเรียน", "01/01/2520"),
    "1100800000070": ("AB1111111111", "น้องใหม่", "อายุน้อย", "01/01/2555"),  # under 20
}
BANKS = {  # bank_code -> account number length
    "KBANK": 10, "SCB": 10, "KTB": 10, "BBL": 10, "BAY": 10,
    "TTB": 10, "LHB": 10, "UOB": 10, "GSB": 12, "KKP": 10,
}
BANK_ACCOUNTS = {  # (bank_code, account_number) -> account holder name
    ("KBANK", "1234567890"): "สมชาย ใจดี",
    ("SCB", "9876543210"): "สมหญิง รักเรียน",
    ("GSB", "020000000001"): "สมชาย ใจดี",
}
BANK_DOWN = {"UOB"}  # simulates a bank whose verification API times out
REGISTERED_PHONES = {"0812345678"}
USED_CITIZEN_IDS = {"3100600000013"}


@dataclass
class Session:
    phone: str
    ref_code: str
    otp: str
    otp_issued_at: float
    otp_attempts: int = 0
    steps: set = field(default_factory=set)
    full_name: str | None = None


SESSIONS: dict[str, Session] = {}

app = Flask(__name__)


# --- helpers ----------------------------------------------------------------
def respond(ok: bool, http: int, service_code: str, message: str, data: dict | None = None):
    body = {
        "status": "SUCCESS" if ok else "FAILED",
        "code": http,
        "service_code": service_code,
        "service_message": message,
        "data": data or {},
    }
    return jsonify(body), http


def thai_id_is_valid(cid: str) -> bool:
    if not re.fullmatch(r"[1-8]\d{12}", cid):
        return False
    total = sum(int(d) * (13 - i) for i, d in enumerate(cid[:12]))
    return (11 - total % 11) % 10 == int(cid[12])


def normalise_phone(raw: str) -> str | None:
    """Accept 0XXXXXXXXX, +66XXXXXXXXX, 66XXXXXXXXX, with optional spaces/dashes."""
    digits = re.sub(r"[\s-]", "", raw or "")
    if digits.startswith("+66"):
        digits = "0" + digits[3:]
    elif digits.startswith("66") and len(digits) == 11:
        digits = "0" + digits[2:]
    return digits if re.fullmatch(r"0[689]\d{8}", digits) else None


def parse_be_date(text: str) -> date | None:
    m = re.fullmatch(r"(\d{2})/(\d{2})/(\d{4})", text or "")
    if not m:
        return None
    d, mth, y_be = map(int, m.groups())
    try:
        return date(y_be - 543, mth, d)
    except ValueError:
        return None


def get_session():
    token = request.headers.get("X-Registration-Token", "")
    return SESSIONS.get(token)


def body() -> dict:
    return request.get_json(silent=True) or {}


# --- endpoints --------------------------------------------------------------
@app.post("/api/phone-check")
def phone_check():
    raw = body().get("phone_number")
    if raw in (None, ""):
        return respond(False, 400, "QA-4002", "phone_number is required", {"phone_number": raw})
    phone = normalise_phone(str(raw))
    if not phone:
        return respond(False, 400, "QA-4001", "invalid Thai mobile number", {"phone_number": raw})

    # resend cooldown per phone number
    for s in SESSIONS.values():
        if s.phone == phone and time.time() - s.otp_issued_at < OTP_RESEND_COOLDOWN_SECONDS:
            return respond(False, 429, "QA-4291", "please wait before requesting a new OTP", {"phone_number": phone})

    token = secrets.token_hex(16)
    ref = secrets.token_hex(2).upper()
    SESSIONS[token] = Session(phone, ref, f"{secrets.randbelow(10**6):06d}", time.time())
    if phone in REGISTERED_PHONES:
        return respond(True, 200, "QA-2008", "phone number already registered, continue to login",
                       {"phone_number": phone, "flow": "login", "ref_code": ref, "registration_token": token})
    return respond(True, 200, "QA-2007", "phone number is available",
                   {"phone_number": phone, "flow": "register", "ref_code": ref, "registration_token": token})


@app.post("/api/otp-check")
def otp_check():
    s = get_session()
    if not s:
        return respond(False, 401, "QA-4010", "invalid or missing registration token")
    otp, ref = str(body().get("otp", "")), body().get("ref_code")
    if ref != s.ref_code:
        return respond(False, 400, "QA-4014", "reference code does not match")
    if not re.fullmatch(r"\d{6}", otp):
        return respond(False, 400, "QA-4015", "OTP must be 6 digits")
    if s.otp_attempts >= OTP_MAX_ATTEMPTS:
        return respond(False, 423, "QA-4013", "too many wrong attempts, request a new OTP")
    if time.time() - s.otp_issued_at > OTP_TTL_SECONDS:
        return respond(False, 400, "QA-4012", "OTP expired")
    if otp != s.otp:
        s.otp_attempts += 1
        return respond(False, 400, "QA-4011", "OTP is incorrect",
                       {"remaining_attempts": OTP_MAX_ATTEMPTS - s.otp_attempts})
    s.steps.add("otp")
    s.otp = ""  # one-time: cannot be replayed
    return respond(True, 200, "QA-2001", "OTP verified", {"phone_number": s.phone})


@app.post("/api/identity-check")
def identity_check():
    s = get_session()
    if not s:
        return respond(False, 401, "QA-4010", "invalid or missing registration token")
    if "otp" not in s.steps:
        return respond(False, 403, "QA-4030", "previous step not completed")
    b = body()
    cid = str(b.get("citizen_id", ""))
    laser = str(b.get("laser_code", "")).upper().replace("-", "")
    first, last = str(b.get("first_name", "")).strip(), str(b.get("last_name", "")).strip()
    dob = parse_be_date(b.get("birth_date", ""))

    if not thai_id_is_valid(cid):
        return respond(False, 400, "QA-4021", "invalid citizen ID")
    if not re.fullmatch(r"[A-Z]{2}\d{10}", laser):
        return respond(False, 400, "QA-4022", "invalid laser code format")
    if not re.fullmatch(r"[฀-๿]+", first) or not re.fullmatch(r"[฀-๿]+", last):
        return respond(False, 400, "QA-4026", "name must be in Thai")
    if not dob or dob > date.today():
        return respond(False, 400, "QA-4027", "invalid birth date")
    if cid in USED_CITIZEN_IDS:
        return respond(False, 409, "QA-4025", "citizen ID already linked to another account")
    record = DOPA.get(cid)
    if not record or record != (laser, first, last, b.get("birth_date")):
        return respond(False, 400, "QA-4023", "identity data does not match the registry")
    today = date.today()
    age = today.year - dob.year - ((today.month, today.day) < (dob.month, dob.day))
    if age < MIN_AGE:
        return respond(False, 400, "QA-4024", f"applicant must be at least {MIN_AGE} years old")
    s.steps.add("identity")
    s.full_name = f"{first} {last}"
    return respond(True, 200, "QA-2002", "identity verified", {"citizen_id": cid[:1] + "XXXXXXXX" + cid[-4:]})


@app.post("/api/bank-check")
def bank_check():
    s = get_session()
    if not s:
        return respond(False, 401, "QA-4010", "invalid or missing registration token")
    if "identity" not in s.steps:
        return respond(False, 403, "QA-4030", "previous step not completed")
    b = body()
    bank, acc = str(b.get("bank_code", "")).upper(), re.sub(r"-", "", str(b.get("account_number", "")))
    name = str(b.get("account_name", "")).strip()
    if bank not in BANKS:
        return respond(False, 400, "QA-4031", "bank not supported")
    if not re.fullmatch(rf"\d{{{BANKS[bank]}}}", acc):
        return respond(False, 400, "QA-4032", f"{bank} account number must be {BANKS[bank]} digits")
    if bank in BANK_DOWN:
        return respond(False, 503, "QA-5031", "bank verification temporarily unavailable, please retry")
    holder = BANK_ACCOUNTS.get((bank, acc))
    if not holder:
        return respond(False, 400, "QA-4033", "bank account not found")
    if holder != name or holder != s.full_name:
        return respond(False, 400, "QA-4034", "account name does not match verified identity")
    s.steps.add("bank")
    return respond(True, 200, "QA-2003", "bank account verified", {"account_number": "XXXXXX" + acc[-4:]})


@app.post("/api/register")
def register():
    s = get_session()
    if not s:
        return respond(False, 401, "QA-4010", "invalid or missing registration token")
    if not {"otp", "identity", "bank"} <= s.steps:
        return respond(False, 403, "QA-4041", "registration steps not completed",
                       {"missing": sorted({"otp", "identity", "bank"} - s.steps)})
    if s.phone in REGISTERED_PHONES:
        return respond(False, 409, "QA-4091", "phone number already registered")
    REGISTERED_PHONES.add(s.phone)
    return respond(True, 200, "QA-2010", "registration completed", {"phone_number": s.phone})


# --- test-only helpers (would sit behind a feature flag in a real non-prod env)
@app.get("/__test__/otp/<token>")
def peek_otp(token: str):
    s = SESSIONS.get(token)
    return (jsonify({"otp": s.otp}), 200) if s else (jsonify({}), 404)


@app.post("/__test__/expire-otp/<token>")
def expire_otp(token: str):
    s = SESSIONS.get(token)
    if s:
        s.otp_issued_at -= OTP_TTL_SECONDS + 1
    return jsonify({}), 204


@app.post("/__test__/reset")
def reset():
    SESSIONS.clear()
    REGISTERED_PHONES.clear()
    REGISTERED_PHONES.add("0812345678")
    return jsonify({}), 204


# --- Robot Framework library wrapper ----------------------------------------
from robot.api.deco import keyword, library  # noqa: E402
from werkzeug.serving import make_server  # noqa: E402
import threading  # noqa: E402


@library(scope="GLOBAL")
class registration_stub:  # noqa: N801
    def __init__(self) -> None:
        self._server = None

    @keyword("Start Registration Stub")
    def start(self) -> str:
        """Start the stub once per run on a free port and return its base URL."""
        if self._server is None:
            self._server = make_server("127.0.0.1", 0, app)
            threading.Thread(target=self._server.serve_forever, daemon=True).start()
        return f"http://127.0.0.1:{self._server.server_port}"

    @keyword("Stop Registration Stub")
    def stop(self) -> None:
        if self._server:
            self._server.shutdown()
            self._server = None


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5055)
