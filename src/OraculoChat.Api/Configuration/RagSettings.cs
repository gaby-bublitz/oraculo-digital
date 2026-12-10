using Microsoft.Extensions.Options;

namespace OraculoChat.Api.Configuration;

/// <summary>
/// Configuração do serviço Python RAG.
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
    public string ServiceToken { get; set; } = string.Empty;

    public int TimeoutSeconds { get; set; } = DefaultTimeoutSeconds;

    /// <summary>BaseUrl sempre terminada em "/", para os caminhos relativos funcionarem.</summary>
    public Uri GetBaseUri() => new(BaseUrl.EndsWith('/') ? BaseUrl : BaseUrl + "/");

    public static void Bind(RagSettings settings, IConfiguration configuration)
    {
        var baseUrl = configuration[BaseUrlKey];
        settings.BaseUrl = string.IsNullOrWhiteSpace(baseUrl) ? DefaultBaseUrl : baseUrl.Trim();
        settings.ServiceToken = configuration[ServiceTokenKey] ?? string.Empty;
        settings.TimeoutSeconds = int.TryParse(configuration[TimeoutSecondsKey], out var seconds) && seconds > 0
            ? seconds
            : DefaultTimeoutSeconds;
    }
}

/// <summary>
/// Validação na inicialização: a aplicação não sobe sem CSHARP_RAG_TOKEN
/// ou com RAG_BASE_URL inválida. A mensagem nunca inclui o valor do token.
/// </summary>
public sealed class RagSettingsValidator : IValidateOptions<RagSettings>
{
    public ValidateOptionsResult Validate(string? name, RagSettings options)
    {
        var errors = new List<string>();

        if (string.IsNullOrWhiteSpace(options.ServiceToken))
        {
            errors.Add(
                $"A variável {RagSettings.ServiceTokenKey} não foi definida. " +
                "Defina-a por variável de ambiente ou, localmente, com " +
                $"'dotnet user-secrets set {RagSettings.ServiceTokenKey} <valor>'. " +
                "Ela deve ser igual à CSHARP_RAG_TOKEN configurada no serviço RAG.");
        }

        if (!Uri.TryCreate(options.BaseUrl, UriKind.Absolute, out var uri)
            || (uri.Scheme != Uri.UriSchemeHttp && uri.Scheme != Uri.UriSchemeHttps))
        {
            errors.Add($"A variável {RagSettings.BaseUrlKey} deve ser uma URL http(s) absoluta (ex.: {RagSettings.DefaultBaseUrl}).");
        }

        return errors.Count == 0 ? ValidateOptionsResult.Success : ValidateOptionsResult.Fail(errors);
    }
}
