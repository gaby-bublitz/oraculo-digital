using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using OraculoChat.Api.Rag;

namespace OraculoChat.Api.Tests.Infrastructure;

/// <summary>
/// Sobe a API em memória com configuração de teste. Usa o ambiente "Testing"
/// para não carregar os user-secrets de quem roda os testes. O RAG é
/// substituído pelo <see cref="FakeRagHandler"/> (nenhuma chamada de rede real).
/// </summary>
public class ConfiguredChatApiFactory(
    string secret,
    string ragServiceToken = TestTokens.RagServiceToken,
    string ragBaseUrl = TestTokens.RagBaseUrl,
    string ragTimeoutSeconds = "90") : WebApplicationFactory<Program>
{
    public FakeRagHandler Rag { get; } = new();

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Testing");
        builder.UseSetting("JWT_SECRET", secret);
        builder.UseSetting("JWT_ISSUER", TestTokens.Issuer);
        builder.UseSetting("JWT_AUDIENCE", TestTokens.Audience);
        builder.UseSetting("CSHARP_RAG_TOKEN", ragServiceToken);
        builder.UseSetting("RAG_BASE_URL", ragBaseUrl);
        builder.UseSetting("RAG_TIMEOUT_SECONDS", ragTimeoutSeconds);

        builder.ConfigureTestServices(services =>
            services.AddHttpClient(RagClient.HttpClientName)
                .ConfigurePrimaryHttpMessageHandler(() => Rag));
    }
}

/// <summary>Fixture padrão: segredo de 32 bytes (tokens HS256).</summary>
public sealed class ChatApiFactory() : ConfiguredChatApiFactory(TestTokens.Secret32);

/// <summary>Fixture com segredo de 64 bytes, para validar tokens HS512.</summary>
public sealed class ChatApiFactory64() : ConfiguredChatApiFactory(TestTokens.Secret64);

/// <summary>Fixture com RAG_TIMEOUT_SECONDS=1, para testar o 504.</summary>
public sealed class ChatApiFactoryShortTimeout() : ConfiguredChatApiFactory(TestTokens.Secret32, ragTimeoutSeconds: "1");
