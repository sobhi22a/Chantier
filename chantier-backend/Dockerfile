# syntax=docker/dockerfile:1
# Images de l'API (pre-production puis production, ADR 0022). Jamais utilisees en developpement local.
# Contexte : chantier-backend/. Aucun secret dans l'image : tout vient de variables d'environnement.

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
# Le document OpenAPI (docs/api) est hors du contexte : pas de generation pendant la construction de l'image.
ENV OpenApiGenerateDocuments=false
COPY global.json Directory.Build.props Directory.Packages.props ./
COPY Core/Chantier.Core/Chantier.Core.csproj Core/Chantier.Core/
COPY Core/Chantier.Infrastructure/Chantier.Infrastructure.csproj Core/Chantier.Infrastructure/
COPY WebApi/Chantier.WebApi/Chantier.WebApi.csproj WebApi/Chantier.WebApi/
RUN dotnet restore WebApi/Chantier.WebApi/Chantier.WebApi.csproj
COPY Core/ Core/
COPY WebApi/ WebApi/
RUN dotnet publish WebApi/Chantier.WebApi/Chantier.WebApi.csproj -c Release -o /app/publish --no-restore -p:UseAppHost=false

# Bundle de migrations EF Core : meme procedure qu'en production (jamais de migration au demarrage de l'API).
FROM build AS bundle
# Meme version que Microsoft.EntityFrameworkCore dans Directory.Packages.props.
RUN dotnet tool install dotnet-ef --version 10.0.15 --tool-path /tools
# Chaine factice : exigee par DesignTimeDbContextFactory pendant la construction, aucune connexion n'est ouverte.
RUN ConnectionStrings__ChantierDb="Server=build;Database=build" /tools/dotnet-ef migrations bundle \
    --project Core/Chantier.Infrastructure --startup-project WebApi/Chantier.WebApi \
    --configuration Release --output /app/efbundle

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS migrations
WORKDIR /app
ENV DOTNET_BUNDLE_EXTRACT_BASE_DIR=/tmp
COPY --from=bundle /app/efbundle ./
USER $APP_UID
ENTRYPOINT ["./efbundle"]

# Derniere etape = cible par defaut.
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS api
WORKDIR /app
# Photos et cles hors du dossier de l'application (volume), ecrites par l'utilisateur non privilegie.
RUN mkdir -p /data/photos /data/dp-keys && chown -R $APP_UID /data
COPY --from=build /app/publish ./
USER $APP_UID
ENV ASPNETCORE_HTTP_PORTS=8195
EXPOSE 8195
ENTRYPOINT ["dotnet", "Chantier.WebApi.dll"]
