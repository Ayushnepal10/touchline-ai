# Touchline AI

A personal football intelligence command center for Premier League, La Liga, Bundesliga, Serie A, and Ligue 1.

## What is here

- Responsive match center, live score stream, favorites, league tables, scoring leaderboards, per-90 calculations, fixture event and statistics detail.
- Explicit synthetic demo fixtures, not a historical snapshot or current match data.
- Optional server-only API-Football integration with central adaptive polling, HTTP SSE fan-out, stale-feed signaling, in-memory snapshot caches, per-fixture request coalescing, and persisted daily request counters.
- Optional Azure OpenAI v1 chat completions grounded in the provider snapshot. A transparent deterministic local analyst is available in demo mode or when the AI endpoint fails.
- VO₂ max estimate for **user-entered, already measured** maximum and resting heart rates: 15.3 × HRmax / HRrest. This is an indirect estimate from research in well-trained men, not a clinical measurement or a real footballer's wearable data. No professional athlete biometric data is fabricated. Session estimates remain on the browser.

## Run locally

Requires Node.js 22+; no package dependencies for the app.

```bash
npm test
npm start
# Open http://localhost:8080
```

Without provider credentials the dashboard clearly runs demo mode. To enable the provider locally, copy `.env.example` to `.env` and fill in the credentials privately, then run:

```bash
node --env-file=.env server/index.js
```

Never share or commit the .env file. Server code uses the API-Football direct API, not RapidAPI. Check the season setting (European seasons use their starting year).

## Deploy to your Azure subscription

You can deploy into your existing personal subscription with the Azure CLI. Verify current region/plan prices and your Azure credit terms before provisioning. The script creates a dedicated Linux B1 App Service plan and Web App, one instance, Always On and HTTPS. App password is required. It does not purchase a sports data subscription or provision a model deployment; configure both separately.

1. Get an API-Football key: https://www.api-football.com/pricing
2. In Azure AI Foundry, deploy an available economical chat model (e.g. GPT-4.1-mini if offered for your region/subscription). Note the resource endpoint, deployment name and key. Choose a pay-as-you-go deployment, not provisioned throughput.
3. Install Azure CLI and authenticate with `az login`. Select the desired subscription with `az account set --subscription <id>`.
4. Execute `bash scripts/deploy-azure.sh`. It prompts for values including secrets without echoing. The script creates resources and may incur costs. It prints the actual web app URL after deployment.
5. Open the Azure URL and enter the private app username/password. Verify /api/health shows provider and AI configuration. Check the dashboard's feed and try a chat question.
6. Set a resource-group budget in Azure Cost Management (e.g. $40, $55 and $70 alerts), with an email notification at 50%, 80%, and 100%. Budget alerts do not automatically stop spending. Configure a low model TPM limit; the code also has an independent AI request cap and bounded response size.

The bundled GitHub workflow runs checks and supports manual publishing to an existing Azure app via a repository publish-profile secret. Alternatively use Azure Deployment Center with GitHub OIDC (preferred for long-term operation). For an external repo:

```bash
gh auth login
git init
git add .
git commit -m "Build Touchline AI"
gh repo create touchline-ai --private --source=. --remote=origin --push
gh repo view --web
```

Or create an empty private GitLab project and push to its remote. After Azure setup, GitHub Settings → Secrets and variables → Actions: configure `AZURE_WEBAPP_NAME` as a repository variable and `AZURE_WEBAPP_PUBLISH_PROFILE` as a secret only if using the provided optional workflow. App settings (API keys) remain in Azure, not GitHub. The included workflow is manual to avoid surprise deployments.

## Cost and latency plan

Illustrative estimate for a low-traffic private workload as of December 2026 (prices may vary):
- Azure App Service Linux B1: official pricing page lists $13.14/month. Reserve $16.
- Azure OpenAI pay-as-you-go usage: allocate $15 (budget allocation, not fixed).
- Monitoring, optional logging and Azure contingency: reserve $10–13. The app does not provision paid monitoring.
- API-Football Pro: $16/month separately billed, 7,500 requests/day. Ultra is $26/month, 75,000 requests/day. The Azure credit generally does not pay for the external data provider.
- Total planning target $54–60/month, leaving room under $70. No actual cost guarantee.

Public feed data may be updated every 15 seconds, but provider recommends one request per minute, and timing varies by competition. Default 15-second polling is only during/in the lead-up to live matches; set `FOOTBALL_POLL_SECONDS=60` to match provider recommendation or if terms require. Idle live checks occur once per minute, today’s fixtures every 5 minutes, tables hourly and scorer rankings every 3 hours. Each change is pushed to connected browsers as SSE, so users do not generate separate polling requests. Score delivery cannot be guaranteed lag-free. The API key and caps live only on the server. Single instance required because caches and request coalescing are local; usage counters persist on /home/data (best-effort filesystem durability). No public unauthenticated production deployment; high availability, persistent historical data, formal identity, telemetry integration, and distributed quota controls are follow-on features. For high traffic, move ingestion into a dedicated worker, use Azure Web PubSub, shared cache/storage and Entra ID authentication.

### Source references
- API-Football docs: https://www.api-football.com/documentation-v3
- API-Football pricing: https://www.api-football.com/pricing
- Azure App Service pricing: https://azure.microsoft.com/en-us/pricing/details/app-service/linux/
- Azure OpenAI v1 API: https://learn.microsoft.com/en-us/azure/foundry/openai/latest
- Azure CLI deployment: https://learn.microsoft.com/en-us/cli/azure/webapp
- VO₂ estimation research: https://pubmed.ncbi.nlm.nih.gov/14624296/

## Testing and limitations
`npm test` checks normalization (null score preservation, provider statuses, statistics). `npm run check` validates JavaScript syntax. Provider and model end-to-end testing requires your own credentials and service deployment. The preview displays simulated data and local analytics. Provider data licensing, competition coverage and display rights must be verified before public release.

## Azure Container Apps alternative
A Dockerfile is included for a consumption-based Azure Container Apps deployment. This is useful if your subscription has zero App Service B1 quota. Deploy with Azure CLI after registering Microsoft.App, Microsoft.ContainerRegistry, and Microsoft.OperationalInsights:
```bash
az containerapp up --name touchline-ai --resource-group rg-touchline-ai --location eastus2 --source . --ingress external --target-port 8080
```
For a public portfolio demo, configure no provider or model secrets; an authenticated data deployment requires APP_PASSWORD and server-side keys. Scale to zero for a demo and cap replicas at one. Use durable storage for rate counters before activating paid credentials.

See [architecture and design decisions](docs/architecture.md) for the deployment topology, tradeoffs, data constraints and validation steps.

The Container Apps CI workflow tests the source and builds a container. Manual deployment requires a separately configured, suitably scoped GitHub OIDC federated identity. Configure GitHub repository variables only after authorizing that integration; never put long-lived keys in repository files.
