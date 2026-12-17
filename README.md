# Touchline AI ⚽

**Football intelligence on Microsoft Azure** — a personal portfolio project by Ayush Nepal.

[Open the deployed dashboard](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/) · [Download complete source](Touchline-AI-Phase-2-Source.zip) · [Backend health](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/api/health)

> Deployment status: Azure Container Apps is running the public demo. All displayed match fixtures, standings and player statistics in demo mode are illustrative. Azure OpenAI GPT-4.1-mini is deployed and the dashboard chatbot has been tested end-to-end. The sports feed is not connected yet; all match statistics remain synthetic until an entitled provider is configured.

## Product

- Match center for Premier League, La Liga, Bundesliga, Serie A and Ligue 1
- Fixture status, scoring leaders, league tables, per-90 analytics, saved matches and drill-downs
- Azure OpenAI GPT-4.1-mini chatbot with snapshot grounding and deterministic fallback
- Pre-match form outlook, derived transparently from table statistics; not a calibrated prediction
- Performance lab for user-entered, measured maximum and resting heart rates; VO₂ max estimate, not professional-player wearable telemetry or a clinical measurement
- Responsive dashboard and explicit data freshness / demo status

## Architecture


authoring source → Docker image → Azure Container Registry → Azure Container Apps (HTTPS)


authorized data provider → Node.js ingestion / cache → SSE stream → browser dashboard


snapshot + user question → optional Azure OpenAI chat endpoint → grounded answer

The deployed container uses an Azure-managed identity with scoped AcrPull access to its own registry, external HTTPS ingress, 0–1 replicas, and a server-only Azure OpenAI secret; no sports provider credentials. Scale-to-zero can cause a cold start. The optional provider adapter includes request coalescing, adaptive polling and daily request caps. The browser receives updates after polling; it cannot guarantee instant goal delivery. Quota usage is persisted to a mounted Azure Files volume; the deployment is deliberately single-replica. Free-tier provider mode limits the app to 90 calls/day with nominal ten-minute active polling and hourly idle polling. Public model calls are capped at 10/day. These are best-effort app limits, not a billing guarantee.

## Run the complete project locally

The full runnable source tree (frontend, backend, tests, Dockerfile, documentation and CI workflows) is in [Touchline-AI-Phase-2-Source.zip](Touchline-AI-Phase-2-Source.zip). Extract it to an empty folder; run these commands from that folder, not the outer repository. Node.js 22+ is required.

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
- [x] Provision Azure OpenAI GPT-4.1-mini and validate grounded synthetic-context responses
- [x] Add durable Azure Files usage tracking; confirmed quota file creation
- [ ] Add production authentication, distributed rate limits and observability before public live-feed operation
- [x] Configure repository-scoped OIDC identity, app/registry roles and GitHub Actions CI (first test run passed)
- [x] Verify manual deployment workflow end-to-end ([successful GitHub Actions run](https://github.com/Ayushnepal10/touchline-ai/actions/runs/49970397329))

No actual API keys or deployment secrets are in this repository. Professional footballers' biometric data is not fabricated. See the archive's detailed README and architecture document for provider setup, cost planning, limitations and references.
