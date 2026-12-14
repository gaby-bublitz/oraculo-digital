using OraculoChat.Api.Tests.Infrastructure;

namespace OraculoChat.Api.Tests;

public class StartupConfigurationTests
{
    [Theory]
    [InlineData("", "não foi definida")]
    [InlineData("segredo-curto-de-teste", "o mínimo é 32 bytes")]
    // 31 bytes em UTF-8 (o "ç" ocupa 2 bytes): ainda abaixo do mínimo.
    [InlineData("segredo-de-teste-ç-31-bytes-00", "o mínimo é 32 bytes")]
    public void Inicializacao_SemSegredoOuSegredoCurto_Falha(string secret, string expectedMessage)
    {
        using var factory = new ConfiguredChatApiFactory(secret);

        var exception = Assert.ThrowsAny<Exception>(() => factory.CreateClient());

        var messages = string.Join(" | ", Flatten(exception).Select(e => e.Message));
        Assert.Contains("JWT_SECRET", messages);
        Assert.Contains(expectedMessage, messages);
        // A mensagem de erro nunca deve expor o valor do segredo.
        if (secret.Length > 0)
        {
            Assert.DoesNotContain(secret, messages);
        }
    }

    [Theory]
    [InlineData("", "http://localhost:8000", "CSHARP_RAG_TOKEN")]
    [InlineData("token-interno-de-teste", "nao-e-url", "RAG_BASE_URL")]
    [InlineData("token-interno-de-teste", "ftp://rag:8000", "RAG_BASE_URL")]
    public void Inicializacao_ConfiguracaoDoRagInvalida_Falha(string serviceToken, string baseUrl, string expectedVariable)
    {
        using var factory = new ConfiguredChatApiFactory(TestTokens.Secret32, serviceToken, baseUrl);

        var exception = Assert.ThrowsAny<Exception>(() => factory.CreateClient());

        var messages = string.Join(" | ", Flatten(exception).Select(e => e.Message));
        Assert.Contains(expectedVariable, messages);
        if (serviceToken.Length > 0)
        {
            Assert.DoesNotContain(serviceToken, messages);
        }
    }

    private static IEnumerable<Exception> Flatten(Exception exception)
    {
        for (Exception? current = exception; current is not null; current = current.InnerException)
        {
            yield return current;
            if (current is AggregateException aggregate)
            {
                foreach (var inner in aggregate.InnerExceptions.SelectMany(Flatten))
                {
                    yield return inner;
                }
            }
        }
    }
}
