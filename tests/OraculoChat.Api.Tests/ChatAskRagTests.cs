using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using OraculoChat.Api.Tests.Infrastructure;

namespace OraculoChat.Api.Tests;

/// <summary>Integração de POST /api/chat/ask com o serviço RAG (simulado).</summary>
public class ChatAskRagTests : IClassFixture<ChatApiFactory>
{
    private const string AskPath = "/api/chat/ask";
    private readonly ChatApiFactory _factory;

    public ChatAskRagTests(ChatApiFactory factory)
    {
        _factory = factory;
        _factory.Rag.Reset();
    }

    private async Task<HttpResponseMessage> AskAsync(string token, string question = "  Como solicitar acesso?  ")
    {
        var client = _factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        return await client.PostAsJsonAsync(AskPath, new { question });
    }

    private void RagRespondsWith(HttpStatusCode status, string json = "{}") =>
        _factory.Rag.Responder = (_, _) => Task.FromResult(FakeRagHandler.Json(status, json));

    private static async Task AssertProblemAsync(HttpResponseMessage response, HttpStatusCode expected)
    {
        Assert.Equal(expected, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal((int)expected, doc.RootElement.GetProperty("status").GetInt32());
    }

    [Fact]
    public async Task EncaminhaMesmoJwtServiceTokenEPerguntaSemEspacos()
    {
        var token = TestTokens.Create();

        var response = await AskAsync(token);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var request = Assert.Single(_factory.Rag.Requests);
        Assert.Equal(HttpMethod.Post, request.Method);
        Assert.Equal("/internal/rag/query", request.Path);
        Assert.Equal($"Bearer {token}", request.Authorization);
        Assert.Equal(TestTokens.RagServiceToken, request.ServiceToken);
        using var body = JsonDocument.Parse(request.Body);
        Assert.Equal("Como solicitar acesso?", body.RootElement.GetProperty("question").GetString());
    }

    [Fact]
    public async Task RespostaDoRagDevolvidaNoMesmoFormato()
    {
        var response = await AskAsync(TestTokens.Create());

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        var root = doc.RootElement;
        Assert.Equal("00000000-0000-4000-8000-000000000003", root.GetProperty("query_id").GetString());
        Assert.Equal("answered", root.GetProperty("status").GetString());
        Assert.Equal("Abra uma solicitação pelo portal interno.", root.GetProperty("answer").GetString());
        var source = Assert.Single(root.GetProperty("sources").EnumerateArray());
        Assert.Equal("document", source.GetProperty("type").GetString());
        Assert.Equal("2026-12-01", source.GetProperty("date").GetString());
        Assert.Equal("p. 2", source.GetProperty("locator").GetString());
        Assert.Equal(0, root.GetProperty("divergences").GetArrayLength());
    }

    [Theory]
    [InlineData("conflict")]
    [InlineData("insufficient_evidence")]
    public async Task OutrosStatusDeNegocio_Retorna200(string status)
    {
        RagRespondsWith(HttpStatusCode.OK, FakeRagHandler.AnsweredJson.Replace("\"answered\"", $"\"{status}\""));

        var response = await AskAsync(TestTokens.Create());

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        using var doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal(status, doc.RootElement.GetProperty("status").GetString());
    }

    [Fact]
    public async Task PerguntaInvalida_NaoChamaORag()
    {
        await AskAsync(TestTokens.Create(), question: "   ");
        Assert.Empty(_factory.Rag.Requests);
    }

    [Fact]
    public async Task RagRetorna403_Retorna403()
    {
        RagRespondsWith(HttpStatusCode.Forbidden, """{"detail":"Access denied"}""");
        await AssertProblemAsync(await AskAsync(TestTokens.Create()), HttpStatusCode.Forbidden);
    }

    [Fact]
    public async Task RagRetorna503_Retorna503()
    {
        RagRespondsWith(HttpStatusCode.ServiceUnavailable, """{"detail":"Query not available yet"}""");

        var response = await AskAsync(TestTokens.Create());

        await AssertProblemAsync(response, HttpStatusCode.ServiceUnavailable);
        // O detalhe interno do RAG não é repassado ao cliente.
        Assert.DoesNotContain("Query not available yet", await response.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task RagForaDoAr_Retorna503()
    {
        _factory.Rag.Responder = (_, _) => throw new HttpRequestException(HttpRequestError.ConnectionError, "recusado");
        await AssertProblemAsync(await AskAsync(TestTokens.Create()), HttpStatusCode.ServiceUnavailable);
    }

    [Theory]
    [InlineData(HttpStatusCode.InternalServerError)]
    [InlineData(HttpStatusCode.UnprocessableEntity)]
    [InlineData(HttpStatusCode.Unauthorized)]
    public async Task RagRetornaStatusInesperado_Retorna502(HttpStatusCode status)
    {
        RagRespondsWith(status);
        await AssertProblemAsync(await AskAsync(TestTokens.Create()), HttpStatusCode.BadGateway);
    }

    [Theory]
    [InlineData("não é json")]
    [InlineData("""{"status":"answered"}""")]
    [InlineData("""{"query_id":"00000000-0000-4000-8000-000000000003","status":"desconhecido","answer":"x","sources":[],"divergences":[]}""")]
    public async Task RagRetornaJsonForaDoContrato_Retorna502(string json)
    {
        RagRespondsWith(HttpStatusCode.OK, json);
        await AssertProblemAsync(await AskAsync(TestTokens.Create()), HttpStatusCode.BadGateway);
    }
}

public class ChatAskRagTimeoutTests(ChatApiFactoryShortTimeout factory) : IClassFixture<ChatApiFactoryShortTimeout>
{
    [Fact]
    public async Task RagNaoRespondeNoTimeout_Retorna504()
    {
        factory.Rag.Responder = async (_, cancellationToken) =>
        {
            await Task.Delay(TimeSpan.FromSeconds(30), cancellationToken);
            return new HttpResponseMessage(HttpStatusCode.OK);
        };
        var client = factory.CreateClient();
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", TestTokens.Create());

        var response = await client.PostAsJsonAsync("/api/chat/ask", new { question = "Olá?" });

        Assert.Equal(HttpStatusCode.GatewayTimeout, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }
}
