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

        // Readiness.
        group.MapGet("/ready", Ready).WithName("Ready");
        group.MapGet("/health/ready", Ready).WithName("HealthReady");

        return app;
    }

    private static IResult Live() => TypedResults.Ok(Up);

    // TODO: no passo do RAG, verificar a disponibilidade do serviço Python RAG
    // (RAG_BASE_URL) e responder 503 em ProblemDetails quando ele estiver fora.
    private static IResult Ready() => TypedResults.Ok(Up);
}
