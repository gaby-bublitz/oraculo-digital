using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;

namespace OraculoChat.Api.Tests.Infrastructure;

/// <summary>
/// Sobe a API em memória com configuração de teste. Usa o ambiente "Testing"
/// para não carregar os user-secrets de quem roda os testes.
/// </summary>
public class ConfiguredChatApiFactory(string secret) : WebApplicationFactory<Program>
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Testing");
        builder.UseSetting("JWT_SECRET", secret);
        builder.UseSetting("JWT_ISSUER", TestTokens.Issuer);
        builder.UseSetting("JWT_AUDIENCE", TestTokens.Audience);
    }
}

/// <summary>Fixture padrão: segredo de 32 bytes (tokens HS256).</summary>
public sealed class ChatApiFactory() : ConfiguredChatApiFactory(TestTokens.Secret32);

/// <summary>Fixture com segredo de 64 bytes, para validar tokens HS512.</summary>
public sealed class ChatApiFactory64() : ConfiguredChatApiFactory(TestTokens.Secret64);
