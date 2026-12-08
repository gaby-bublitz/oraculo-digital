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
