"""Validates every registration API response against the envelope from the challenge brief."""
from jsonschema import validate
from robot.api.deco import keyword

ENVELOPE_SCHEMA = {
    "type": "object",
    "required": ["status", "code", "service_code", "service_message", "data"],
    "properties": {
        "status": {"enum": ["SUCCESS", "FAILED"]},
        "code": {"type": "integer"},
        "service_code": {"type": "string", "pattern": r"^QA-\d{4}$"},
        "service_message": {"type": "string", "minLength": 1},
        "data": {"type": "object"},
    },
    "additionalProperties": False,
}


@keyword("Response Envelope Should Match Contract")
def response_envelope_should_match_contract(body: dict) -> None:
    validate(body, ENVELOPE_SCHEMA)
