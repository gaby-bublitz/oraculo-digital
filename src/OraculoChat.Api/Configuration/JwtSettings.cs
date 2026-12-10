using System.Text;
using Microsoft.Extensions.Options;

namespace OraculoChat.Api.Configuration;

/// <summary>
/// Parâmetros para validar o JWT emitido pelo backend Java (jjwt).
/// Lidos somente de variáveis de ambiente / IConfiguration (chaves planas):
/// JWT_SECRET, JWT_ISSUER e JWT_AUDIENCE.
/// </summary>
public sealed class JwtSettings
{
    public const string SecretKey = "JWT_SECRET";
    public const string IssuerKey = "JWT_ISSUER";
    public const string AudienceKey = "JWT_AUDIENCE";

    public const string DefaultIssuer = "oraculo-digital-auth";
    public const string DefaultAudience = "oraculo-digital-services";

    /// <summary>Tamanho mínimo exigido pela jjwt para HMAC (256 bits).</summary>
    public const int MinSecretBytes = 32;

    public string Secret { get; set; } = string.Empty;
    public string Issuer { get; set; } = DefaultIssuer;
    public string Audience { get; set; } = DefaultAudience;

    /// <summary>
    /// Mesma interpretação do backend Java: secret.getBytes(UTF_8).
    /// </summary>
    public byte[] GetSecretBytes() => Encoding.UTF8.GetBytes(Secret);

    public static void Bind(JwtSettings settings, IConfiguration configuration)
    {
        settings.Secret = configuration[SecretKey] ?? string.Empty;
        settings.Issuer = NonEmptyOr(configuration[IssuerKey], DefaultIssuer);
        settings.Audience = NonEmptyOr(configuration[AudienceKey], DefaultAudience);
    }

    private static string NonEmptyOr(string? value, string fallback) =>
        string.IsNullOrWhiteSpace(value) ? fallback : value;
}

/// <summary>
/// Validação executada na inicialização (ValidateOnStart): a aplicação não sobe
/// sem um JWT_SECRET adequado. A mensagem nunca inclui o valor do segredo.
/// </summary>
public sealed class JwtSettingsValidator : IValidateOptions<JwtSettings>
{
    public ValidateOptionsResult Validate(string? name, JwtSettings options)
    {
        if (string.IsNullOrEmpty(options.Secret))
        {
            return ValidateOptionsResult.Fail(
                $"A variável {JwtSettings.SecretKey} não foi definida. " +
                "Defina-a por variável de ambiente ou, localmente, com 'dotnet user-secrets set JWT_SECRET <valor>'. " +
                "Ela deve ser a mesma chave usada pelo backend Java para assinar os tokens.");
        }

        var length = options.GetSecretBytes().Length;
        if (length < JwtSettings.MinSecretBytes)
        {
            return ValidateOptionsResult.Fail(
                $"A variável {JwtSettings.SecretKey} tem {length} bytes em UTF-8; " +
                $"o mínimo é {JwtSettings.MinSecretBytes} bytes (256 bits) para assinatura HMAC.");
        }

        return ValidateOptionsResult.Success;
    }
}
