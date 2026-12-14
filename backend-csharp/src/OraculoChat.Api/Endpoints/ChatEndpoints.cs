using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Net.Http.Headers;
using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;
using OraculoChat.Api.Rag;

namespace OraculoChat.Api.Endpoints;

public static class ChatEndpoints
{
    public const int MaxQuestionLength = 4000;

    /// <summary>Corpo de POST /api/chat/ask.</summary>
    /// <remarks>
    /// Os atributos só documentam o contrato no OpenAPI; a validação real
    /// (com Trim) é feita no handler. Em tempo de execução o JSON ainda pode
    /// trazer "question" nulo ou ausente, e isso vira 400.
    /// </remarks>
    public sealed record AskRequest(
        [property: Description("Pergunta do usuário, com 1 a 4000 caracteres (espaços nas pontas são ignorados).")]
        [property: StringLength(MaxQuestionLength, MinimumLength = 1)]
        string Question);

    public static IEndpointRouteBuilder MapChatEndpoints(this IEndpointRouteBuilder app)
    {
        var group = app.MapGroup("/api/chat")
            .WithTags("Chat")
            .RequireAuthorization();

        group.MapPost("/ask", Ask)
            .WithName("AskQuestion")
            .WithSummary("Envia uma pergunta ao Oráculo Digital")
            .WithDescription(
                "Requer JWT emitido pelo serviço de autenticação. A pergunta é encaminhada ao serviço RAG " +
                "com o mesmo JWT; a resposta segue o contrato do RAG (status answered, conflict ou insufficient_evidence).")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden)
            .ProducesProblem(StatusCodes.Status502BadGateway)
            .ProducesProblem(StatusCodes.Status503ServiceUnavailable)
            .ProducesProblem(StatusCodes.Status504GatewayTimeout);

        // GET /api/chat/history: opcional no contrato, fica para um passo futuro.

        return app;
    }

    private static async Task<Results<Ok<RagQueryResponse>, ValidationProblem, ProblemHttpResult>> Ask(
        AskRequest request,
        HttpContext httpContext,
        ClaimsPrincipal user,
        RagClient ragClient,
        ILoggerFactory loggerFactory,
        CancellationToken cancellationToken)
    {
        var logger = loggerFactory.CreateLogger("OraculoChat.Api.Chat");

        // O JWT já foi validado pelo middleware; aqui só se exige que o sub seja UUID
        // e se recupera o token bruto para repassá-lo ao RAG.
        var userJwt = AuthenticationHeaderValue.TryParse(httpContext.Request.Headers.Authorization, out var header)
                      && string.Equals(header.Scheme, "Bearer", StringComparison.OrdinalIgnoreCase)
            ? header.Parameter
            : null;

        if (!Guid.TryParse(user.FindFirstValue("sub"), out var userId) || string.IsNullOrEmpty(userJwt))
        {
            httpContext.Response.Headers.WWWAuthenticate = "Bearer";
            return TypedResults.Problem(
                statusCode: StatusCodes.Status401Unauthorized,
                title: "Não autorizado",
                detail: "Token de acesso ausente ou inválido.");
        }

        var question = request.Question?.Trim();
        if (string.IsNullOrEmpty(question) || question.Length > MaxQuestionLength)
        {
            return TypedResults.ValidationProblem(
                new Dictionary<string, string[]>
                {
                    ["question"] = [$"O campo 'question' é obrigatório e deve ter entre 1 e {MaxQuestionLength} caracteres."],
                },
                title: "Requisição inválida");
        }

        // Nunca logar o conteúdo da pergunta nem o token acima de Debug.
        logger.LogInformation("Pergunta recebida do usuário {UserId} ({Length} caracteres)", userId, question.Length);
        logger.LogDebug("Conteúdo da pergunta: {Question}", question);

        var result = await ragClient.QueryAsync(question, userJwt, cancellationToken);
        if (result.Response is { } answer)
        {
            logger.LogInformation("Resposta do RAG {QueryId} com status {Status}", answer.QueryId, answer.Status);
            return TypedResults.Ok(answer);
        }

        return result.Failure switch
        {
            RagFailure.AccessDenied => TypedResults.Problem(
                statusCode: StatusCodes.Status403Forbidden,
                title: "Acesso negado",
                detail: "Você não tem permissão para consultar o Oráculo."),
            RagFailure.Unavailable => TypedResults.Problem(
                statusCode: StatusCodes.Status503ServiceUnavailable,
                title: "Serviço indisponível",
                detail: "O serviço de conhecimento está indisponível no momento. Tente novamente mais tarde."),
            RagFailure.Timeout => TypedResults.Problem(
                statusCode: StatusCodes.Status504GatewayTimeout,
                title: "Tempo esgotado",
                detail: "O serviço de conhecimento demorou demais para responder. Tente novamente."),
            _ => TypedResults.Problem(
                statusCode: StatusCodes.Status502BadGateway,
                title: "Resposta inválida",
                detail: "O serviço de conhecimento retornou uma resposta inesperada."),
        };
    }
}
