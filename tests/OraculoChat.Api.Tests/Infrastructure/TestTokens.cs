using System.Text;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace OraculoChat.Api.Tests.Infrastructure;

/// <summary>
/// Gera JWTs no mesmo formato do backend Java (jjwt). Segredos FICTÍCIOS,
/// usados apenas nos testes — nunca reaproveitar em nenhum ambiente.
/// </summary>
public static class TestTokens
{
    public const string Issuer = "oraculo-digital-auth";
    public const string Audience = "oraculo-digital-services";

    /// <summary>Segredo fictício de exatamente 32 bytes (jjwt usaria HS256).</summary>
    public const string Secret32 = "segredo-de-teste-32-bytes-000000";

    /// <summary>Segredo fictício de 64 bytes (jjwt usaria HS512).</summary>
    public const string Secret64 = "segredo-de-teste-com-64-bytes-para-hs512-00000000000000000000000";

    /// <summary>X-Service-Token fictício enviado ao RAG nos testes.</summary>
    public const string RagServiceToken = "token-interno-de-teste";

    /// <summary>URL fictícia do RAG (as chamadas são atendidas pelo FakeRagHandler).</summary>
    public const string RagBaseUrl = "http://rag.teste:8000";

    public static readonly Guid UserId = Guid.Parse("3f2c1a9e-7b4d-4e8a-9c61-2d5f0b8e7a13");

    public static string Create(
        string secret = Secret32,
        string algorithm = SecurityAlgorithms.HmacSha256,
        string issuer = Issuer,
        string audience = Audience,
        DateTime? expires = null,
        string? subject = null)
    {
        var now = DateTime.UtcNow;
        var exp = expires ?? now.AddHours(8);
        // Mantém iat/nbf sempre antes de exp (inclusive para tokens já expirados).
        var issuedAt = exp <= now ? exp.AddHours(-8) : now;

        var descriptor = new SecurityTokenDescriptor
        {
            Issuer = issuer,
            Audience = audience,
            IssuedAt = issuedAt,
            NotBefore = issuedAt,
            Expires = exp,
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secret)), algorithm),
            Claims = new Dictionary<string, object>
            {
                ["sub"] = subject ?? UserId.ToString(),
                ["email"] = "usuario.teste@example.com",
                ["roles"] = new[] { "USER" },
                ["departments"] = new[] { "TI", "RH" },
            },
        };

        return new JsonWebTokenHandler { SetDefaultTimesOnTokenCreation = false }.CreateToken(descriptor);
    }
}
