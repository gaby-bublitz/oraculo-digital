using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text.Json;
using Microsoft.Extensions.Options;
using OraculoChat.Api.Configuration;

namespace OraculoChat.Api.Rag;

/// <summary>Motivo de uma consulta ao RAG não ter retornado resposta.</summary>
public enum RagFailure
{
    /// <summary>O RAG negou o acesso (403): usuário sem permissão ou credencial interna recusada.</summary>
    AccessDenied,

    /// <summary>RAG fora do ar, recusou a conexão ou respondeu 503.</summary>
    Unavailable,

    /// <summary>O RAG não respondeu dentro de RAG_TIMEOUT_SECONDS.</summary>
    Timeout,

    /// <summary>Resposta inesperada (outro status ou JSON fora do contrato).</summary>
    InvalidResponse,
}

/// <summary>Resultado de <see cref="RagClient.QueryAsync"/>: resposta ou falha.</summary>
public sealed record RagQueryResult(RagQueryResponse? Response, RagFailure? Failure)
{
    public static RagQueryResult Ok(RagQueryResponse response) => new(response, null);
    public static RagQueryResult Fail(RagFailure failure) => new(null, failure);
}

/// <summary>
/// Cliente HTTP do serviço Python RAG. Nunca loga o JWT, o X-Service-Token
/// nem o conteúdo da pergunta.
/// </summary>
public sealed class RagClient(HttpClient httpClient, IOptions<RagSettings> options, ILogger<RagClient> logger)
{
    public const string HttpClientName = "rag";
    public const string ServiceTokenHeader = "X-Service-Token";
    public const string QueryPath = "internal/rag/query";
    public const string HealthPath = "health";

    /// <summary>Timeout do health check do RAG (independe de RAG_TIMEOUT_SECONDS).</summary>
    private static readonly TimeSpan HealthTimeout = TimeSpan.FromSeconds(3);

    private readonly RagSettings _settings = options.Value;

    /// <summary>
    /// Encaminha a pergunta a POST /internal/rag/query repassando o MESMO JWT
    /// do usuário e o X-Service-Token (CSHARP_RAG_TOKEN).
    /// </summary>
    public async Task<RagQueryResult> QueryAsync(string question, string userJwt, CancellationToken cancellationToken)
    {
        using var request = new HttpRequestMessage(HttpMethod.Post, QueryPath)
        {
            Content = JsonContent.Create(new RagQueryRequest(question)),
        };
        request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", userJwt);
        request.Headers.Add(ServiceTokenHeader, _settings.ServiceToken);

        using var timeout = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        timeout.CancelAfter(TimeSpan.FromSeconds(_settings.TimeoutSeconds));

        HttpResponseMessage response;
        try
        {
            response = await httpClient.SendAsync(request, HttpCompletionOption.ResponseHeadersRead, timeout.Token);
        }
        catch (OperationCanceledException) when (!cancellationToken.IsCancellationRequested)
        {
            logger.LogWarning("RAG não respondeu em {TimeoutSeconds} s", _settings.TimeoutSeconds);
            return RagQueryResult.Fail(RagFailure.Timeout);
        }
        catch (HttpRequestException ex)
        {
            logger.LogWarning("Falha ao conectar no RAG: {Error}", ex.HttpRequestError);
            return RagQueryResult.Fail(RagFailure.Unavailable);
        }

        using (response)
        {
            switch (response.StatusCode)
            {
                case HttpStatusCode.OK:
                    break;
                case HttpStatusCode.Forbidden:
                    logger.LogWarning("RAG respondeu 403 (usuário sem permissão ou X-Service-Token recusado)");
                    return RagQueryResult.Fail(RagFailure.AccessDenied);
                case HttpStatusCode.ServiceUnavailable:
                    logger.LogWarning("RAG respondeu 503 (dependência indisponível ou consulta desabilitada)");
                    return RagQueryResult.Fail(RagFailure.Unavailable);
                default:
                    logger.LogError("RAG respondeu status inesperado {StatusCode}", (int)response.StatusCode);
                    return RagQueryResult.Fail(RagFailure.InvalidResponse);
            }

            try
            {
                var body = await response.Content.ReadFromJsonAsync<RagQueryResponse>(timeout.Token);
                if (body is null)
                {
                    logger.LogError("RAG respondeu 200 com corpo vazio");
                    return RagQueryResult.Fail(RagFailure.InvalidResponse);
                }

                return RagQueryResult.Ok(body);
            }
            catch (JsonException)
            {
                logger.LogError("RAG respondeu 200 com JSON fora do contrato");
                return RagQueryResult.Fail(RagFailure.InvalidResponse);
            }
            catch (OperationCanceledException) when (!cancellationToken.IsCancellationRequested)
            {
                logger.LogWarning("RAG não terminou a resposta em {TimeoutSeconds} s", _settings.TimeoutSeconds);
                return RagQueryResult.Fail(RagFailure.Timeout);
            }
        }
    }

    /// <summary>GET /health do RAG: true se respondeu 2xx dentro do timeout.</summary>
    public async Task<bool> IsHealthyAsync(CancellationToken cancellationToken)
    {
        using var timeout = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        timeout.CancelAfter(HealthTimeout);

        try
        {
            using var response = await httpClient.GetAsync(HealthPath, timeout.Token);
            return response.IsSuccessStatusCode;
        }
        catch (Exception ex) when (ex is HttpRequestException
                                   || (ex is OperationCanceledException && !cancellationToken.IsCancellationRequested))
        {
            return false;
        }
    }
}
