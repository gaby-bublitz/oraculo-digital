import hmac


class ServiceAuthenticationUnavailable(Exception):
    pass


class InvalidServiceToken(Exception):
    pass


def validate_service_token(
    received: str | None,
    expected: str | None,
) -> None:

    if not expected or not expected.strip():
        raise ServiceAuthenticationUnavailable(
            "Internal authentication unavailable"
        )

    if not received:
        raise InvalidServiceToken(
            "Invalid service credentials"
        )

    if not hmac.compare_digest(
        received.encode("utf-8"),
        expected.encode("utf-8"),
    ):
        raise InvalidServiceToken(
            "Invalid service credentials"
        )
