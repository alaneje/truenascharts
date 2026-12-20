# TrueNAS Charts (Dragonfish) — Agent & Chart Guidelines

## Golden Rule for Custom App Charts (`common` v1.2.9 / `ix.v1.common`)
All custom self-hosted apps in this repository use **iX Systems' `common` v1.2.9** library (`ix.v1.common.loader.init` / `ix.v1.common.loader.apply`), **NOT** the older TrueCharts / bjw-s schema.

**Reference Templates:** Mirror `charts/accountable/1.0.0/` or `charts/faceytalk/1.0.1/`.

Every custom chart **must** include:
- `templates/common.yaml` merging `secrets`, `workload`, `service`, and rendering `portal` before calling `ix.v1.common.loader.apply`.
- `templates/_<app>.tpl` defining:
  - `secret:` for sensitive values (e.g. `DATABASE_URL`, `NEXTAUTH_SECRET`) referenced via `secretKeyRef`.
  - Optional `imagePullSecret:` (`registry: "ghcr.io"`, `username`, `password`, `email`, `targetSelectAll: true`) gated by a boolean toggle in `questions.yaml`.
  - `workload.<app>` (`enabled: true`, `primary: true`, `type: Deployment`) with `podSpec.containers.<app>` (`imageSelector: image`, UID/GID `568`, `env:`, `envList:`, and HTTP `probes`).
- `templates/_service.tpl` defining `service.<app>` (`enabled: true`, `primary: true`, `type: NodePort`, `targetSelector: <app>`, `ports.webui` with `port` & `nodePort` in `9000–65535` and `targetPort` matching the container port).
- `templates/_portal.tpl` defining the `portal` `ConfigMap` (`path`, `port`, `protocol`, `host: $node_ip`) paired with `portals.web_portal` in `questions.yaml`.
- `templates/NOTES.txt` calling `{{ include "ix.v1.common.lib.chart.notes" $ }}`.
- Version bumps must create a new version directory (`1.0.x`) rather than mutating an already-published version.

### Mandatory Verification Before Pushing
Always run `helm template` and confirm it outputs a real **Secret**, **Portal ConfigMap**, **NodePort Service**, and **Deployment** (never empty output!):
```bash
helm template <app> charts/<app>/<version> -f charts/<app>/<version>/ix_values.yaml \
  --set <app>Config.databaseUrl="postgresql://user:pass@192.168.1.234:15432/<db>"
```

---

## Known Broken Chart: `charts/pottytracker` (Notes If Revisited)
`charts/pottytracker/1.0.0` through `1.0.6` **never booted in TrueNAS** because they were written using the old TrueCharts / bjw-s schema while depending on `ix.v1.common` v1.2.9. Running `helm template` on `1.0.6` exits `0` with **zero Kubernetes resources rendered**.

### What Needs Fixing (Create `charts/pottytracker/1.0.7/` Mirroring `accountable` / `faceytalk` `1.0.1`)
1. **Add `workload.pottytracker` (`templates/_pottytracker.tpl`):**
   - `1.0.0`–`1.0.6` only defined top-level `image:`, so `ix.v1.common` never created a Deployment or Pod.
   - Define `workload.pottytracker` (`enabled: true`, `primary: true`, `type: Deployment`) with container `pottytracker`, `imageSelector: image`, `runAsUser: 568`, `runAsGroup: 568`, `PORT: "3000"`, `HOSTNAME: "0.0.0.0"`, `NODE_ENV: "production"`.
2. **Move `DATABASE_URL` into a Kubernetes Secret + Container `env`:**
   - `1.0.1`–`1.0.6` set top-level `.Values.env.DATABASE_URL` in `templates/common.yaml`, which `ix.v1.common` ignores.
   - Replace the 5 separate `potty_db` fields in `questions.yaml` with a single required `pottytrackerConfig.databaseUrl` (`DATABASE_URL`), store it in `secret.pottytracker-secrets`, and mount it via `secretKeyRef` under `workload.pottytracker.podSpec.containers.pottytracker.env`.
3. **Fix `service` schema and NodePort (`templates/_service.tpl`):**
   - `service.main` in `1.0.6` lacked `enabled: true`, `primary: true`, `type: NodePort`, `targetSelector: pottytracker`, and `ports.main.enabled: true` — so no Service was created.
   - Default `webPort` to a valid NodePort in `9000–65535` (e.g. `30065`) targeting container port `3000` (port `3000` is below the Kubernetes NodePort range).
4. **Fix private GHCR pull secret (`questions.yaml` + `_pottytracker.tpl`):**
   - Replace `imageSelector.pullSecrets` (ignored by `ix.v1.common`) with the `enablePullSecret` + `imagePullSecret.ghcr` block used by `accountable` and `faceytalk`.
5. **Add Portal ConfigMap, Health Probes, and `NOTES.txt`:**
   - Add `templates/_portal.tpl` + `portals.web_portal` in `questions.yaml` so TrueNAS displays the **Open** button.
   - Add HTTP liveness/readiness/startup probes on port `3000` (verify whether the app exposes `/api/health` or `/`).
   - Add `templates/NOTES.txt`.
6. **Verify before pushing:**
   - Run `helm template pottytracker charts/pottytracker/1.0.7 ...` and confirm Secret, Portal ConfigMap, NodePort Service, and Deployment all render properly.
