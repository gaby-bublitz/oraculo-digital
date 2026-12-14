using Microsoft.Extensions.Options;
using OraculoChat.Api.Configuration;

namespace OraculoChat.Api.Rag;

public static class RagServiceCollectionExtensions
{
    /// <summary>
    /// Registra as RagSettings (validadas na inicialização) e o <see cref="RagClient"/>.
    /// </summary>
    public static IServiceCollection AddRagClient(this IServiceCollection services)
    {
        services.AddSingleton<IValidateOptions<RagSettings>, RagSettingsValidator>();
        services.AddOptions<RagSettings>()
            .Configure<IConfiguration>(RagSettings.Bind)
            .ValidateOnStart();

        services.AddHttpClient<RagClient>(RagClient.HttpClientName, (sp, client) =>
        {
            var settings = sp.GetRequiredService<IOptions<RagSettings>>().Value;
            client.BaseAddress = settings.GetBaseUri();
            // O timeout é controlado por chamada no RagClient (RAG_TIMEOUT_SECONDS).
            client.Timeout = Timeout.InfiniteTimeSpan;
        });

        return services;
    }
}
