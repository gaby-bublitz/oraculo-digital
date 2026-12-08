using System.Text.Json.Nodes;
using Microsoft.AspNetCore.OpenApi;
using Microsoft.OpenApi;
using OraculoChat.Api.Endpoints;

namespace OraculoChat.Api.OpenApi;

/// <summary>
/// Exemplo de corpo exibido no Swagger UI ("Try it out" já vem preenchido).
/// </summary>
internal sealed class ExampleSchemaTransformer : IOpenApiSchemaTransformer
{
    public Task TransformAsync(OpenApiSchema schema, OpenApiSchemaTransformerContext context, CancellationToken cancellationToken)
    {
        if (context.JsonTypeInfo.Type == typeof(ChatEndpoints.AskRequest))
        {
            schema.Examples =
            [
                new JsonObject { ["question"] = "Qual é a política de férias da empresa?" },
            ];
        }

        return Task.CompletedTask;
    }
}
