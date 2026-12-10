using System.Net;
using System.Text;

namespace OraculoChat.Api.Tests.Infrastructure;

/// <summary>
/// Substitui o serviço Python RAG nos testes. Cada teste pode trocar o
/// <see cref="Responder"/>; as requisições recebidas ficam em <see cref="Requests"/>.
/// </summary>
public sealed class FakeRagHandler : HttpMessageHandler
{
    public const string AnsweredJson = """
        {
          "query_id": "00000000-0000-4000-8000-000000000003",
          "status": "answered",
          "answer": "Abra uma solicitação pelo portal interno.",
          "sources": [
            {
              "source_id": "00000000-0000-4000-8000-000000000001",
              "source_version_id": "00000000-0000-4000-8000-000000000002",
              "type": "document",
              "title": "Manual de acessos",
              "date": "2026-12-01",
              "locator": "p. 2"
            }
          ],
          "divergences": []
        }
        """;

    public sealed record CapturedRequest(HttpMethod Method, string Path, string? Authorization, string? ServiceToken, string Body);

    private readonly List<CapturedRequest> _requests = [];

    public IReadOnlyList<CapturedRequest> Requests
    {
        get { lock (_requests) { return [.. _requests]; } }
    }

    public Func<HttpRequestMessage, CancellationToken, Task<HttpResponseMessage>> Responder { get; set; } = DefaultResponder;

    public void Reset()
    {
        lock (_requests) { _requests.Clear(); }
        Responder = DefaultResponder;
    }

    public static HttpResponseMessage Json(HttpStatusCode status, string json) =>
        new(status) { Content = new StringContent(json, Encoding.UTF8, "application/json") };

    private static Task<HttpResponseMessage> DefaultResponder(HttpRequestMessage request, CancellationToken _) =>
        Task.FromResult(request.RequestUri!.AbsolutePath switch
        {
            "/health" => Json(HttpStatusCode.OK, """{"status":"UP"}"""),
            "/internal/rag/query" => Json(HttpStatusCode.OK, AnsweredJson),
            _ => new HttpResponseMessage(HttpStatusCode.NotFound),
        });

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        var body = request.Content is null ? string.Empty : await request.Content.ReadAsStringAsync(cancellationToken);
        var captured = new CapturedRequest(
            request.Method,
            request.RequestUri!.AbsolutePath,
            request.Headers.Authorization?.ToString(),
            request.Headers.TryGetValues("X-Service-Token", out var values) ? values.Single() : null,
            body);
        lock (_requests) { _requests.Add(captured); }

        return await Responder(request, cancellationToken);
    }
}
