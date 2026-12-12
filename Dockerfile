FROM mcr.microsoft.com/dotnet/sdk:11.0.101-alpine3.24@sha256:92a0af16d2c12d44bcbac29e985153764654e7242a42f3627cb5e03aa0a71a73 AS build
WORKDIR /src
COPY ["src/Directory.Build.props", "src/Directory.Build.props"]
COPY ["src/PokerPlanning/", "src/PokerPlanning/"]
RUN dotnet restore "src/PokerPlanning/PokerPlanning.csproj" --locked-mode
COPY . .
RUN dotnet publish "src/PokerPlanning/PokerPlanning.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0.14-alpine3.24@sha256:486297ae006e95ee2ee3112a2c03e3d26e41fbbc64b7a29e28e7a18cc36b12bb AS final
WORKDIR /app
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
  CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
USER $APP_UID
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "PokerPlanning.dll"]
