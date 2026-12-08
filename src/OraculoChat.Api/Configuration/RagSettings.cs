namespace OraculoChat.Api.Configuration;

/// <summary>
/// Configuração do serviço Python RAG. Já prevista, mas ainda SEM USO:
/// o cliente do RAG será implementado no próximo passo.
/// Variáveis: RAG_BASE_URL, CSHARP_RAG_TOKEN e RAG_TIMEOUT_SECONDS.
/// </summary>
public sealed class RagSettings
{
    public const string BaseUrlKey = "RAG_BASE_URL";
    public const string ServiceTokenKey = "CSHARP_RAG_TOKEN";
    public const string TimeoutSecondsKey = "RAG_TIMEOUT_SECONDS";

    public const string DefaultBaseUrl = "http://localhost:8000";
    public const int DefaultTimeoutSeconds = 90;

    public string BaseUrl { get; set; } = DefaultBaseUrl;

    /// <summary>Enviado ao RAG no header X-Service-Token. Nunca logar.</summary>
    public string? ServiceToken { get; set; }

    public int TimeoutSeconds { get; set; } = DefaultTimeoutSeconds;

    public static void Bind(RagSettings settings, IConfiguration configuration)
    {
        var baseUrl = configuration[BaseUrlKey];
        settings.BaseUrl = string.IsNullOrWhiteSpace(baseUrl) ? DefaultBaseUrl : baseUrl;
        settings.ServiceToken = configuration[ServiceTokenKey];
        settings.TimeoutSeconds = int.TryParse(configuration[TimeoutSecondsKey], out var seconds) && seconds > 0
            ? seconds
            : DefaultTimeoutSeconds;
    }
}
