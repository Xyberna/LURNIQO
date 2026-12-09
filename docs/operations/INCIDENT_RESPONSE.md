# Incident Response Runbook

**Status:** Draft for the current single-host deployment. Contact details and
escalation owners are placeholders and must be completed before launch.
**Last updated:** 2026-12-09

## 1. Severity levels

| Level | Definition | Target response |
|---|---|---|
| SEV-1 | Data breach, exposed secrets, total outage, destructive data loss | Immediate |
| SEV-2 | Authentication down, public catalogue down, migration failure | 30 minutes |
| SEV-3 | Degraded performance, single feature failure | Same business day |
| SEV-4 | Minor bug, no user impact | Normal backlog |

## 2. First 10 minutes

1. **Acknowledge** the incident and open a timestamped log.
2. **Preserve evidence** before restarting: copy relevant logs and current
   configuration.
3. **Contain**:
   - If the API may be exposed, stop Tailscale Serve (`tailscale serve reset`) or
     stop the service.
   - If a secret leaked, rotate it immediately.
   - If data is being corrupted, take a database snapshot and stop writes.
4. **Assess** scope: identity, catalogue, database, host, tailnet.
5. **Notify** the incident owner. Do not speculate publicly.

## 3. Diagnostic commands (actual)

```bash
# Service and port
ss -ltnp | grep 8006
ps aux | grep 'bin/main.dart' | grep -v grep

# Health
curl -s -o /dev/null -w 'livez=%{http_code}\n' http://127.0.0.1:8006/livez
curl -s -o /dev/null -w 'readyz=%{http_code}\n' http://127.0.0.1:8006/readyz

# Recent server log (development example)
tail -n 200 /tmp/opencode/lurniqo-server.log

# Tailscale exposure
tailscale status
tailscale serve status

# Database connectivity (production)
pg_isready --host=127.0.0.1 --port=5432 --dbname=lurniqo
```

## 4. Common incidents

### 4.1 API unreachable

1. Check the process and port.
2. Check `/readyz`; if it fails, inspect PostgreSQL.
3. Inspect startup logs for migration or configuration errors.
4. Verify `SERVERPOD_BIND_ADDRESS=127.0.0.1` and port 8006.
5. Restart under the supervisor; confirm health before re-enabling Serve.

### 4.2 Identity login failing

1. `POST /identity/configuration` — check `providerReachable`,
   `configured`, issuer and client id.
2. Verify tailnet reachability to the identity issuer.
3. Check discovery and JWKS fetch errors in server logs.
4. Confirm the access token `iss` and `aud` match the configured issuer and
   client id.
5. Do **not** disable verification or `XYBER_IDENTITY_ALLOW_INSECURE` to "fix"
   production.

### 4.3 Suspected token or secret compromise

1. Rotate the database/service secret and the identity client secret.
2. Reduce access-token lifetime at the provider if possible.
3. Revoke provider sessions/tokens through XyberIdentity.
4. Inspect `audit_logs` and `serverpod_session_log` for anomalous access.
5. If local access may be stolen, disable affected `app_users` rows.
6. Record scope, timeline and notification obligations.

### 4.4 Migration failure / schema drift

1. Do not retry blindly; read the error.
2. Stop the service to prevent partial writes.
3. Restore the pre-migration dump if the schema is inconsistent.
4. If only the migration registry drifted, use Serverpod's repair migration
   tooling **after** a backup and review.
5. Re-apply in staging before production.

### 4.5 Public content leak (draft exposed)

1. Identify the endpoint and query; public paths must filter
   `status = published`.
2. Unpublish or disable the affected item/endpoint.
3. Check whether owner/review data was returned.
4. Add a regression test before redeploying.

### 4.6 Database corruption or loss

1. Stop writes.
2. Preserve the failed volume.
3. Restore the latest verified dump to an isolated database and validate.
4. Follow [BACKUP_RESTORE.md](BACKUP_RESTORE.md).
5. Only cut over after acceptance criteria pass.

## 5. Communication

- Internal: incident channel with timestamped updates.
- External: only after facts are verified and legal/owner approval is obtained.
- Breach notification: follow applicable law and organisational policy; legal
  contact details are **not yet documented**.

## 6. Post-incident

1. Write a blameless review within 5 business days.
2. Record root cause, impact, detection and response times.
3. Add a regression test or control.
4. Update this runbook and the threat model.
5. Track remediation actions to completion.

## 7. Contacts (placeholders — complete before launch)

| Role | Name | Contact |
|---|---|---|
| Incident owner | TODO | TODO |
| Platform/operator | TODO | TODO |
| Security lead | TODO | TODO |
| Legal/privacy | TODO | TODO |
| Identity provider owner | TODO | TODO |

## 8. Escalation triggers

- Any confirmed or suspected personal-data exposure.
- Any secret committed or logged.
- Destructive migration or unexplained data loss.
- Unauthorized catalogue publication or role change.
- Payment/ledger anomaly (once commerce exists).
