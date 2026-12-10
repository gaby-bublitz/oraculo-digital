using Microsoft.AspNetCore.Http.HttpResults;
using OraculoChat.Api.Rag;

namespace OraculoChat.Api.Endpoints;

public static class HealthEndpoints
{
    public sealed record HealthResponse(string Status);

    private static readonly HealthResponse Up = new("UP");

    /// <summary>
    /// Health checks sem autenticação. /health e /ready seguem o padrão dos backends;
    /// /health/live e /health/ready são os usados pelo manifesto Kubernetes do DevOps.
    /// </summary>
    public static IEndpointRouteBuilder MapHealthEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup(string.Empty)
            .WithTags("Health")
            .AllowAnonymous();

        // Liveness: o processo está de pé.
        group.MapGet("/health", Live).WithName("Health");
        group.MapGet("/health/live", Live).WithName("HealthLive");

        // Readiness: depende do serviço RAG estar respondendo.
        group.MapGet("/ready", Ready).WithName("Ready")
            .ProducesProblem(StatusCodes.Status503ServiceUnavailable);
        group.MapGet("/health/ready", Ready).WithName("HealthReady")
            .ProducesProblem(StatusCodes.Status503ServiceUnavailable);

        return app;
    }

    private static Ok<HealthResponse> Live() => TypedResults.Ok(Up);

    // Usa o GET /health do RAG (liveness dele), e não o /ready: o /ready do RAG
    // depende do banco, e uma queda do banco não deve tirar esta API do ar.
    private static async Task<Results<Ok<HealthResponse>, ProblemHttpResult>> Ready(
        RagClient ragClient,
        CancellationToken cancellationToken)
    {
        if (await ragClient.IsHealthyAsync(cancellationToken))
        {
            return TypedResults.Ok(Up);
        }

        return TypedResults.Problem(
            statusCode: StatusCodes.Status503ServiceUnavailable,
            title: "Serviço indisponível",
            detail: "Dependência indisponível: serviço RAG.");
    }
}
