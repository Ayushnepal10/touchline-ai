# Touchline AI ⚽

**Football intelligence on Microsoft Azure** — a personal engineering portfolio by Ayush Nepal.

[Open the deployed dashboard](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/) · [Download the complete Phase 3.1 source](Touchline-AI-Phase-3.1-Source.zip) · [Backend health](https://touchline-ai.greenrock-f2c2b8f2.eastus2.azurecontainerapps.io/api/health)

## Production status

Phase 3.1 is deployed on Azure Container Apps. The free Football-Data.org API was validated for 2026–27 standings and top-ten scorers in all five competitions: Premier League, La Liga, Bundesliga, Serie A and Ligue 1. Production fixtures and tables are sourced from the provider, not simulated. The free plan's scores and schedules are delayed; the UI displays source, freshness and availability. Scorer lists refresh independently and can be temporarily incomplete on startup. No third-party logos or photos are redistributed.

Football data provided by the Football-Data.org API.

## Features

- Match center: rolling nine-day fixture window, provider score/status, favorites and league filters.
- Full league tables with independently tracked sync times; goal and assist totals where provided, unavailable fields explicitly marked.
- Azure OpenAI GPT-4.1-mini analyst grounded in the loaded snapshot, plus a deterministic fallback; production chatbot verified with a current Premier League standings question.
- Match outlook from available team statistics as a transparent illustrative estimate rather than a prediction guarantee.
- VO₂ max estimation lab from user-entered measured heart rates; no invented professional-player biometric data.
- Responsive dashboard, Server-Sent Events (SSE), source attribution, stale-data warnings and visible usage controls.

## Cloud architecture


default-free provider → Node.js ingestion/cache → SSE → dashboard

snapshot + question → Azure OpenAI → grounded answer

GitHub Actions → test + build → scoped OIDC identity → Azure Container Registry → Azure Container Apps

Azure uses managed identity for registry pull, HTTPS ingress, 0–1 replicas, and server-only secrets. Azure Files stores daily usage counters. Scale-to-zero may introduce cold starts. Football-Data.org polls every 10 minutes during active/near matches and 15 minutes when idle, with faster initial retries for incomplete tables/scorers; table and scoring refresh periods are two and six hours respectively. SSE pushes completed updates to connected browsers, but cannot eliminate upstream latency. The app caps Football-Data.org at 300 calls/day and Azure AI at 10 calls/day. API-Football's free account is privately tested; its current-season access restrictions and separate public-display-rights requirements mean its optional faster overlay remains disabled. The $50 Azure resource-group budget alert is not a hard spending cap. The two sports provider subscriptions are free; Azure infrastructure and model usage can incur charges.

## Run locally


a. Download and unzip [Touchline-AI-Phase-3.1-Source.zip](Touchline-AI-Phase-3.1-Source.zip).

b. With Node.js 22+, run:

```sh
npm test
npm run check
npm start
```

c. Open http://localhost:8080. Without configured keys, the application visibly runs in demo mode. See the archive's README and environment template for provider configuration, quotas and deployment details. Never commit credentials.

The complete source archive includes the frontend, backend, normalizers, analytics, tests, Dockerfile and documentation. The repository-level workflow runs the test suite and Docker build on pushes and PRs, with Azure publishing gated to manual workflow dispatch. Eleven tests passed locally, including a mocked HTTP integration test. The earlier passwordless OIDC deployment was verified in [this successful GitHub Actions run](https://github.com/Ayushnepal10/touchline-ai/actions/runs/49970397329).

## Limits and next steps

True second-by-second licensed live-event delivery and detailed on-pitch events require a suitable provider entitlement and public display rights. Professional wearable GPS, heart-rate, HRV and VO₂ measurements require consented device integrations or validated tests; match statistics alone cannot produce them. Future improvements include licensed richer match-event coverage, durable data caching across cold starts and user-authorized wearable integration. This project is independent and not affiliated with the leagues, clubs or Microsoft as an official product.
