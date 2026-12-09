using OraculoChat.Api.Auth;
using OraculoChat.Api.Endpoints;
using OraculoChat.Api.OpenApi;
using OraculoChat.Api.Rag;

var builder = WebApplication.CreateBuilder(args);

// Configuração somente por variáveis de ambiente / IConfiguration.
// Localmente, segredos ficam no 'dotnet user-secrets' (fora do repositório).

// Erros sempre em ProblemDetails (application/problem+json).
builder.Services.AddProblemDetails();

// Corpo inválido (ex.: JSON malformado) sempre responde 400 em ProblemDetails,
// também em Development (onde o padrão seria lançar exceção e virar 500).
builder.Services.Configure<RouteHandlerOptions>(options => options.ThrowOnBadRequest = false);

// Passo 2: validação do JWT emitido pelo backend Java.
// Falha na inicialização se JWT_SECRET estiver ausente ou com menos de 32 bytes.
builder.Services.AddOraculoJwtAuthentication();

// Passo 3: cliente do serviço Python RAG.
// Falha na inicialização se CSHARP_RAG_TOKEN estiver ausente ou RAG_BASE_URL for inválida.
builder.Services.AddRagClient();

builder.Services.AddOpenApi(options =>
{
    options.AddDocumentTransformer<BearerSecuritySchemeTransformer>();
    options.AddOperationTransformer<BearerSecurityRequirementTransformer>();
    options.AddSchemaTransformer<ExampleSchemaTransformer>();
});

var app = builder.Build();

app.UseExceptionHandler();
app.UseStatusCodePages();

app.UseAuthentication();
app.UseAuthorization();

// Documento OpenAPI em /openapi/v1.json e Swagger UI em /swagger.
// Para testar rotas protegidas: botão "Authorize" → colar o JWT (sem "Bearer ").
app.MapOpenApi().AllowAnonymous();
app.UseSwaggerUI(options =>
{
    options.SwaggerEndpoint("/openapi/v1.json", "Oráculo Digital - API de chat v1");
    options.DocumentTitle = "Oráculo Digital - API de chat";
    options.EnablePersistAuthorization();
});

app.MapHealthEndpoints();
app.MapChatEndpoints();

app.Run();

// Exposto para os testes de integração (WebApplicationFactory<Program>).
public partial class Program;
