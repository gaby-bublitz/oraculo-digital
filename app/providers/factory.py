import os


def get_provider():
    provider = os.getenv(
        "AI_PROVIDER", "ollama"
    ).lower()

    if provider == "ollama":
        from app.providers.ollama import OllamaProvider
        return OllamaProvider()

    if provider == "bedrock":
        from app.providers.bedrock import BedrockProvider
        return BedrockProvider()

    raise ValueError("Unsupported AI provider")
