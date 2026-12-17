# Touchline AI ⚽

**Football intelligence on Microsoft Azure** — a personal portfolio project by Ayush Nepal.

[Open the deployed dashboard](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/) · [Download complete source](Touchline-AI-Portfolio-Source.zip) · [Backend health](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/api/health)

> Deployment status: Azure Container Apps is running the public demo. All displayed match fixtures, standings and player statistics in demo mode are illustrative. The local analyst works; the live football provider and Azure OpenAI model are not connected yet.

## Product

- Match center for Premier League, La Liga, Bundesliga, Serie A and Ligue 1
- Fixture status, scoring leaders, league tables, per-90 analytics, saved matches and drill-downs
- Data-grounded assistant architecture, with an offline demo analyst
- Performance lab for user-entered, measured maximum and resting heart rates; VO₂ max estimate, not professional-player wearable telemetry or a clinical measurement
- Responsive dashboard and explicit data freshness / demo status

## Architecture


authoring source → Docker image → Azure Container Registry → Azure Container Apps (HTTPS)


authorized data provider → Node.js ingestion / cache → SSE stream → browser dashboard


snapshot + user question → optional Azure OpenAI chat endpoint → grounded answer

The deployed container uses an Azure-managed identity with scoped AcrPull access to its own registry, external HTTPS ingress, 0–1 replicas, and no provider credentials. Scale-to-zero can cause a cold start. The optional provider adapter includes request coalescing, adaptive polling and daily request caps. The browser receives updates after polling; it cannot guarantee instant goal delivery. Rate counters and caches need durable/shared storage before public paid-provider operation.

## Run the complete project locally

The full runnable source tree (frontend, backend, tests, Dockerfile, documentation and CI workflows) is in [Touchline-AI-Portfolio-Source.zip](Touchline-AI-Portfolio-Source.zip). Extract it to an empty folder; run these commands from that folder, not the outer repository. Node.js 22+ is required.

```bash
npm test
npm run check
npm start
# Open http://localhost:8080
```

The archive contains:

```text
dist/                  Dashboard UI and demo data
server/                HTTP API, SSE, football adapter and tests
scripts/               Optional Azure App Service deployment script
.github/workflows/     Optional CI and Azure deployment workflows
docs/architecture.md    Architecture and operational tradeoffs
Dockerfile             Container build
.env.example           Configuration template (no secrets)
README.md              Detailed setup and source references
```

## Deployment and next milestones

The Azure-hosted public demo is deployed and its backend health endpoint passed. The project uses consumption-based Container Apps because App Service B1 quota was unavailable in the selected subscription. A $50/month resource-group budget alert was configured; alerts are not hard spending caps. Actual Azure charges depend on usage; a sports feed subscription is billed separately.

- [x] Build the dashboard, API, local analyst and performance lab
- [x] Validate normalization tests and JavaScript syntax
- [x] Build the Docker image in Azure Container Registry
- [x] Deploy the public demo over HTTPS to Azure Container Apps
- [ ] Connect a licensed sports data feed and verify its coverage, timeliness and display rights
- [ ] Provision a pay-as-you-go Azure OpenAI model and validate grounded responses
- [ ] Add durable quota storage, authentication and production observability before enabling paid connectors publicly
- [ ] Configure scoped GitHub OIDC CI/CD for the deployed app

No actual API keys or deployment secrets are in this repository. Professional footballers' biometric data is not fabricated. See the archive's detailed README and architecture document for provider setup, cost planning, limitations and references.
