using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
using System.Security.Claims;
using Microsoft.AspNetCore.Http.HttpResults;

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
            .WithDescription("Requer JWT emitido pelo serviço de autenticação. Ainda responde 501: integração com o RAG pendente.")
            .ProducesValidationProblem()
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status501NotImplemented);

        // GET /api/chat/history: opcional no contrato, fica para um passo futuro.

        return app;
    }

    private static Results<ValidationProblem, ProblemHttpResult> Ask(
        AskRequest request,
        ClaimsPrincipal user,
        ILoggerFactory loggerFactory)
    {
        var logger = loggerFactory.CreateLogger("OraculoChat.Api.Chat");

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

        if (!Guid.TryParse(user.FindFirstValue("sub"), out var userId))
        {
            return TypedResults.Problem(
                statusCode: StatusCodes.Status401Unauthorized,
                title: "Não autorizado",
                detail: "Token de acesso ausente ou inválido.");
        }

        // Nunca logar o conteúdo da pergunta nem o token acima de Debug.
        logger.LogInformation("Pergunta recebida do usuário {UserId} ({Length} caracteres)", userId, question.Length);
        logger.LogDebug("Conteúdo da pergunta: {Question}", question);

        // TODO: próximo passo — encaminhar a pergunta ao Python RAG em
        // POST {RAG_BASE_URL}/internal/rag/query, repassando o MESMO JWT recebido
        // (header Authorization) e o header X-Service-Token com CSHARP_RAG_TOKEN,
        // respeitando RAG_TIMEOUT_SECONDS.
        return TypedResults.Problem(
            statusCode: StatusCodes.Status501NotImplemented,
            title: "Não implementado",
            detail: "Integração com o RAG pendente");
    }
}
