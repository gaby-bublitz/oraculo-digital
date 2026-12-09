using System.ComponentModel;
using System.Text.Json.Serialization;

namespace OraculoChat.Api.Rag;

// Contrato de POST /internal/rag/query (rag-service, contracts/RAG_API.md).
// A resposta do RAG é devolvida ao app no mesmo formato (snake_case).

/// <summary>Corpo enviado ao RAG.</summary>
public sealed record RagQueryRequest(
    [property: JsonPropertyName("question")] string Question);

/// <summary>Status de negócio da resposta do Oráculo.</summary>
[JsonConverter(typeof(JsonStringEnumConverter<RagQueryStatus>))]
public enum RagQueryStatus
{
    /// <summary>Resposta encontrada nas fontes.</summary>
    [JsonStringEnumMemberName("answered")]
    Answered,

    /// <summary>As fontes divergem entre si (ver "divergences").</summary>
    [JsonStringEnumMemberName("conflict")]
    Conflict,

    /// <summary>Não há evidências suficientes nas fontes autorizadas.</summary>
    [JsonStringEnumMemberName("insufficient_evidence")]
    InsufficientEvidence,
}

/// <summary>Tipo da fonte citada.</summary>
[JsonConverter(typeof(JsonStringEnumConverter<RagSourceType>))]
public enum RagSourceType
{
    [JsonStringEnumMemberName("document")]
    Document,

    [JsonStringEnumMemberName("whatsapp")]
    Whatsapp,

    [JsonStringEnumMemberName("email")]
    Email,

    [JsonStringEnumMemberName("experience")]
    Experience,
}

/// <summary>Fonte usada na resposta.</summary>
public sealed class RagSourceReference
{
    [JsonPropertyName("source_id"), JsonRequired]
    public Guid SourceId { get; init; }

    [JsonPropertyName("source_version_id"), JsonRequired]
    public Guid SourceVersionId { get; init; }

    [JsonPropertyName("type"), JsonRequired]
    public RagSourceType Type { get; init; }

    [JsonPropertyName("title"), JsonRequired]
    public string Title { get; init; } = string.Empty;

    [JsonPropertyName("date"), JsonRequired]
    [Description("Data da fonte (ISO 8601, yyyy-MM-dd).")]
    public DateOnly Date { get; init; }

    [JsonPropertyName("locator")]
    [Description("Localização do trecho na fonte (ex.: \"p. 2\"). Pode ser nulo.")]
    public string? Locator { get; init; }
}

/// <summary>Divergência encontrada entre fontes.</summary>
public sealed class RagDivergence
{
    [JsonPropertyName("description"), JsonRequired]
    public string Description { get; init; } = string.Empty;

    [JsonPropertyName("sources"), JsonRequired]
    public IReadOnlyList<RagSourceReference> Sources { get; init; } = [];
}

/// <summary>Resposta de POST /api/chat/ask (mesmo formato do RAG).</summary>
public sealed class RagQueryResponse
{
    [JsonPropertyName("query_id"), JsonRequired]
    public Guid QueryId { get; init; }

    [JsonPropertyName("status"), JsonRequired]
    [Description("answered | conflict | insufficient_evidence")]
    public RagQueryStatus Status { get; init; }

    [JsonPropertyName("answer"), JsonRequired]
    public string Answer { get; init; } = string.Empty;

    [JsonPropertyName("sources"), JsonRequired]
    public IReadOnlyList<RagSourceReference> Sources { get; init; } = [];

    [JsonPropertyName("divergences"), JsonRequired]
    public IReadOnlyList<RagDivergence> Divergences { get; init; } = [];
}
