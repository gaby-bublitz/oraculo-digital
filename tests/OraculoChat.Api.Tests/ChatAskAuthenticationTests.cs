using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.IdentityModel.Tokens;
using OraculoChat.Api.Tests.Infrastructure;

namespace OraculoChat.Api.Tests;

public class ChatAskAuthenticationTests(ChatApiFactory factory) : IClassFixture<ChatApiFactory>
{
    private const string AskPath = "/api/chat/ask";
    private static readonly object ValidBody = new { question = "Qual é a política de férias?" };

    private async Task<HttpResponseMessage> PostAskAsync(string? bearerToken, object? body = null)
    {
        var client = factory.CreateClient();
        if (bearerToken is not null)
        {
            client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", bearerToken);
        }

        return await client.PostAsJsonAsync(AskPath, body ?? ValidBody);
    }

    private static async Task AssertUnauthorizedProblemAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);

        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal(401, doc.RootElement.GetProperty("status").GetInt32());
        // Não detalha o motivo técnico (expirado, assinatura, issuer...).
        var detail = doc.RootElement.GetProperty("detail").GetString();
        Assert.Equal("Token de acesso ausente ou inválido.", detail);
        Assert.Equal("Bearer", response.Headers.WwwAuthenticate.ToString());
    }

    [Fact]
    public async Task SemToken_Retorna401()
    {
        var response = await PostAskAsync(bearerToken: null);
        await AssertUnauthorizedProblemAsync(response);
    }

    [Fact]
    public async Task TokenExpirado_Retorna401()
    {
        var token = TestTokens.Create(expires: DateTime.UtcNow.AddMinutes(-5));
        await AssertUnauthorizedProblemAsync(await PostAskAsync(token));
    }

    [Fact]
    public async Task IssuerErrado_Retorna401()
    {
        var token = TestTokens.Create(issuer: "outro-emissor");
        await AssertUnauthorizedProblemAsync(await PostAskAsync(token));
    }

    [Fact]
    public async Task AudienceErrada_Retorna401()
    {
        var token = TestTokens.Create(audience: "outra-audiencia");
        await AssertUnauthorizedProblemAsync(await PostAskAsync(token));
    }

    [Fact]
    public async Task AssinadoComOutroSegredo_Retorna401()
    {
        var token = TestTokens.Create(secret: "outro-segredo-de-teste-32-bytes!");
        await AssertUnauthorizedProblemAsync(await PostAskAsync(token));
    }

    [Fact]
    public async Task HeaderSemPrefixoBearer_Retorna401()
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.TryAddWithoutValidation("Authorization", TestTokens.Create());

        var response = await client.PostAsJsonAsync(AskPath, ValidBody);

        await AssertUnauthorizedProblemAsync(response);
    }

    [Fact]
    public async Task SubNaoUuid_Retorna401()
    {
        var token = TestTokens.Create(subject: "nao-e-uuid");
        var response = await PostAskAsync(token);
        Assert.Equal(HttpStatusCode.Unauthorized, response.StatusCode);
    }

    [Fact]
    public async Task TokenValidoHs256_PassaDaAutenticacao_Retorna501()
    {
        var token = TestTokens.Create(TestTokens.Secret32, SecurityAlgorithms.HmacSha256);

        var response = await PostAskAsync(token);

        await AssertNotImplementedAsync(response);
    }

    [Fact]
    public async Task TokenValido_PerguntaVazia_Retorna400()
    {
        var response = await PostAskAsync(TestTokens.Create(), new { question = "" });
        await AssertBadRequestProblemAsync(response);
    }

    [Fact]
    public async Task TokenValido_PerguntaSoEspacos_Retorna400()
    {
        var response = await PostAskAsync(TestTokens.Create(), new { question = "   \t  " });
        await AssertBadRequestProblemAsync(response);
    }

    [Fact]
    public async Task TokenValido_PerguntaAusente_Retorna400()
    {
        var response = await PostAskAsync(TestTokens.Create(), new { });
        await AssertBadRequestProblemAsync(response);
    }

    [Fact]
    public async Task TokenValido_JsonMalformado_Retorna400ProblemDetails()
    {
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", TestTokens.Create());

        var response = await client.PostAsync(AskPath, new StringContent("{malformado", System.Text.Encoding.UTF8, "application/json"));

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }

    [Fact]
    public async Task TokenValido_Pergunta4001Caracteres_Retorna400()
    {
        var response = await PostAskAsync(TestTokens.Create(), new { question = new string('a', 4001) });
        await AssertBadRequestProblemAsync(response);
    }

    [Fact]
    public async Task TokenValido_Pergunta4000CaracteresComEspacosNasPontas_Retorna501()
    {
        var question = "  " + new string('a', 4000) + "  ";
        var response = await PostAskAsync(TestTokens.Create(), new { question });
        await AssertNotImplementedAsync(response);
    }

    internal static async Task AssertNotImplementedAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.NotImplemented, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal("Integração com o RAG pendente", doc.RootElement.GetProperty("detail").GetString());
    }

    private static async Task AssertBadRequestProblemAsync(HttpResponseMessage response)
    {
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.True(doc.RootElement.GetProperty("errors").TryGetProperty("question", out _));
    }
}

public class ChatAskHs512Tests(ChatApiFactory64 factory) : IClassFixture<ChatApiFactory64>
{
    [Fact]
    public async Task TokenValidoHs512_PassaDaAutenticacao_Retorna501()
    {
        var client = factory.CreateClient();
        var token = TestTokens.Create(TestTokens.Secret64, SecurityAlgorithms.HmacSha512);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);

        var response = await client.PostAsJsonAsync("/api/chat/ask", new { question = "Olá?" });

        await ChatAskAuthenticationTests.AssertNotImplementedAsync(response);
    }
}
