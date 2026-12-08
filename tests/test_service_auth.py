import pytest

from app.security.service_auth import (
    validate_service_token,
    InvalidServiceToken,
    ServiceAuthenticationUnavailable,
)


def test_valid_service_token():
    validate_service_token(
        "token-ficticio",
        "token-ficticio",
    )


def test_invalid_service_token():
    with pytest.raises(InvalidServiceToken):
        validate_service_token(
            "token-incorreto",
            "token-ficticio",
        )


@pytest.mark.parametrize("received", [None, ""])
def test_missing_service_token(received):
    with pytest.raises(InvalidServiceToken):
        validate_service_token(
            received,
            "token-ficticio",
        )


@pytest.mark.parametrize("expected", [None, "", " "])
def test_authentication_unavailable(expected):
    with pytest.raises(
        ServiceAuthenticationUnavailable
    ):
        validate_service_token(
            "token-ficticio",
            expected,
        )
