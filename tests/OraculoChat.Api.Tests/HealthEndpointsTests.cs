using System.Net;
using System.Net.Http.Json;
using OraculoChat.Api.Tests.Infrastructure;

namespace OraculoChat.Api.Tests;

public class HealthEndpointsTests : IClassFixture<ChatApiFactory>
{
    private sealed record HealthBody(string Status);

    private readonly ChatApiFactory factory;

    public HealthEndpointsTests(ChatApiFactory factory)
    {
        this.factory = factory;
        factory.Rag.Reset();
    }

    [Theory]
    [InlineData("/ready")]
    [InlineData("/health/ready")]
    public async Task Ready_RagForaDoAr_Retorna503(string path)
    {
        factory.Rag.Responder = (_, _) => throw new HttpRequestException(HttpRequestError.ConnectionError, "recusado");

        var response = await factory.CreateClient().GetAsync(path);

        Assert.Equal(HttpStatusCode.ServiceUnavailable, response.StatusCode);
        Assert.Equal("application/problem+json", response.Content.Headers.ContentType?.MediaType);
    }

    [Theory]
    [InlineData("/health")]
    [InlineData("/health/live")]
    public async Task Live_RagForaDoAr_Continua200(string path)
    {
        factory.Rag.Responder = (_, _) => throw new HttpRequestException(HttpRequestError.ConnectionError, "recusado");

        var response = await factory.CreateClient().GetAsync(path);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
    }

    [Fact]
    public async Task Ready_ConsultaOHealthDoRag()
    {
        await factory.CreateClient().GetAsync("/ready");

        var request = Assert.Single(factory.Rag.Requests);
        Assert.Equal("/health", request.Path);
    }

    [Theory]
    [InlineData("/health")]
    [InlineData("/health/live")]
    [InlineData("/ready")]
    [InlineData("/health/ready")]
    public async Task Health_SemToken_Retorna200Up(string path)
    {
        var client = factory.CreateClient();

        var response = await client.GetAsync(path);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var body = await response.Content.ReadFromJsonAsync<HealthBody>();
        Assert.Equal("UP", body?.Status);
    }

    [Fact]
    public async Task OpenApi_DocumentoPublicadoComEsquemaBearer()
    {
        var client = factory.CreateClient();

        var json = await client.GetStringAsync("/openapi/v1.json");

        Assert.Contains("/api/chat/ask", json);
        Assert.Contains("\"bearer\"", json);
    }

    [Fact]
    public async Task OpenApi_CorpoDoAskObrigatorioComExemploELimites()
    {
        var client = factory.CreateClient();

        using var doc = System.Text.Json.JsonDocument.Parse(await client.GetStringAsync("/openapi/v1.json"));
        var root = doc.RootElement;

        // O corpo não pode ser documentado como "null", senão o Swagger UI não monta o exemplo.
        var bodySchema = root.GetProperty("paths").GetProperty("/api/chat/ask").GetProperty("post")
            .GetProperty("requestBody").GetProperty("content").GetProperty("application/json").GetProperty("schema");
        Assert.False(bodySchema.TryGetProperty("oneOf", out _));

        var askSchema = root.GetProperty("components").GetProperty("schemas").GetProperty("AskRequest");
        Assert.Equal("Qual é a política de férias da empresa?", askSchema.GetProperty("examples")[0].GetProperty("question").GetString());
        var question = askSchema.GetProperty("properties").GetProperty("question");
        Assert.Equal(1, question.GetProperty("minLength").GetInt32());
        Assert.Equal(4000, question.GetProperty("maxLength").GetInt32());
    }

    [Fact]
    public async Task SwaggerUi_PublicadaSemToken()
    {
        var client = factory.CreateClient();

        var response = await client.GetAsync("/swagger/index.html");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Contains("swagger-ui", await response.Content.ReadAsStringAsync());
    }
}
