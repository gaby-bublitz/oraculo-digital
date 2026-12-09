using System.Text.Json.Nodes;
using Microsoft.AspNetCore.OpenApi;
using Microsoft.OpenApi;
using OraculoChat.Api.Endpoints;
using OraculoChat.Api.Rag;

namespace OraculoChat.Api.OpenApi;

/// <summary>
/// Exemplos exibidos no Swagger UI ("Try it out" já vem preenchido e a
/// resposta 200 mostra o formato devolvido pelo RAG).
/// </summary>
internal sealed class ExampleSchemaTransformer : IOpenApiSchemaTransformer
{
    public Task TransformAsync(OpenApiSchema schema, OpenApiSchemaTransformerContext context, CancellationToken cancellationToken)
    {
        var type = context.JsonTypeInfo.Type;

        if (type == typeof(ChatEndpoints.AskRequest))
        {
            schema.Examples =
            [
                new JsonObject { ["question"] = "Qual é a política de férias da empresa?" },
            ];
        }
        else if (type == typeof(RagQueryResponse))
        {
            schema.Examples =
            [
                new JsonObject
                {
                    ["query_id"] = "00000000-0000-4000-8000-000000000003",
                    ["status"] = "answered",
                    ["answer"] = "Abra uma solicitação pelo portal interno.",
                    ["sources"] = new JsonArray
                    {
                        new JsonObject
                        {
                            ["source_id"] = "00000000-0000-4000-8000-000000000001",
                            ["source_version_id"] = "00000000-0000-4000-8000-000000000002",
                            ["type"] = "document",
                            ["title"] = "Manual de acessos",
                            ["date"] = "2026-12-01",
                            ["locator"] = "p. 2",
                        },
                    },
                    ["divergences"] = new JsonArray(),
                },
            ];
        }

        return Task.CompletedTask;
    }
}
