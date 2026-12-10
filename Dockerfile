# syntax=docker/dockerfile:1

# ---- Build ----
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Restaura primeiro só com os arquivos de projeto (aproveita cache de camadas).
COPY global.json ./
COPY src/OraculoChat.Api/OraculoChat.Api.csproj src/OraculoChat.Api/
RUN dotnet restore src/OraculoChat.Api/OraculoChat.Api.csproj

COPY src/ src/
RUN dotnet publish src/OraculoChat.Api/OraculoChat.Api.csproj \
    --configuration Release \
    --no-restore \
    --output /app/publish \
    /p:UseAppHost=false

# ---- Runtime ----
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
USER root

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       --only-upgrade libc6 libc-bin \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app

ENV ASPNETCORE_HTTP_PORTS=8081 \
    # Compatível com readOnlyRootFilesystem: true — desliga o servidor de
    # diagnóstico, que criaria um socket em /tmp.
    DOTNET_EnableDiagnostics=0

COPY --from=build /app/publish .

# Usuário não-root já existente na imagem oficial (UID 1654).
USER $APP_UID

EXPOSE 8081

# JWT_SECRET, CSHARP_RAG_TOKEN etc. são injetados em tempo de execução
# (Secret do Kubernetes) — nunca na imagem.
ENTRYPOINT ["dotnet", "OraculoChat.Api.dll"]
