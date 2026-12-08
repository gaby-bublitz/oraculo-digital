using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using OraculoChat.Api.Configuration;

namespace OraculoChat.Api.Auth;

public static class JwtAuthenticationExtensions
{
    /// <summary>
    /// Registra a validação do JWT emitido pelo backend Java (jjwt).
    /// </summary>
    public static IServiceCollection AddOraculoJwtAuthentication(this IServiceCollection services)
    {
        services.AddSingleton<IValidateOptions<JwtSettings>, JwtSettingsValidator>();
        services.AddOptions<JwtSettings>()
            .Configure<IConfiguration>(JwtSettings.Bind)
            .ValidateOnStart();

        services
            .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
            .AddJwtBearer();

        // Configurado via options para ler as JwtSettings já validadas
        // (e permitir que os testes injetem configuração).
        services.AddOptions<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme)
            .Configure<IOptions<JwtSettings>>((options, jwtOptions) =>
            {
                var jwt = jwtOptions.Value;

                // Mantém os nomes originais das claims (sub, email, roles, departments).
                options.MapInboundClaims = false;
                // Não devolve ao cliente o motivo técnico da falha (expirado, assinatura etc.).
                options.IncludeErrorDetails = false;
                options.SaveToken = false;

                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwt.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwt.Audience,
                    ValidateLifetime = true,
                    RequireExpirationTime = true,
                    ValidateIssuerSigningKey = true,
                    // Mesma chave do Java: secret.getBytes(UTF_8).
                    IssuerSigningKey = new SymmetricSecurityKey(jwt.GetSecretBytes()),
                    // A jjwt escolhe HS256/HS384/HS512 pelo tamanho da chave,
                    // então os três algoritmos HMAC são aceitos (não fixar HS256).
                    ValidAlgorithms =
                    [
                        SecurityAlgorithms.HmacSha256,
                        SecurityAlgorithms.HmacSha384,
                        SecurityAlgorithms.HmacSha512,
                    ],
                    ClockSkew = TimeSpan.FromSeconds(30),
                    NameClaimType = "sub",
                    RoleClaimType = "roles",
                };

                options.Events = new JwtBearerEvents
                {
                    // 401 sempre em ProblemDetails, com mensagem genérica.
                    OnChallenge = async context =>
                    {
                        context.HandleResponse();

                        var response = context.Response;
                        if (response.HasStarted)
                        {
                            return;
                        }

                        response.StatusCode = StatusCodes.Status401Unauthorized;
                        response.Headers.WWWAuthenticate = "Bearer";

                        var problemDetailsService = context.HttpContext.RequestServices
                            .GetRequiredService<IProblemDetailsService>();
                        await problemDetailsService.WriteAsync(new ProblemDetailsContext
                        {
                            HttpContext = context.HttpContext,
                            ProblemDetails = new ProblemDetails
                            {
                                Status = StatusCodes.Status401Unauthorized,
                                Title = "Não autorizado",
                                Detail = "Token de acesso ausente ou inválido.",
                            },
                        });
                    },
                };
            });

        services.AddAuthorization();
        return services;
    }
}
