# Backup and Restore

**Status:** Procedure drafted from standard PostgreSQL tooling. **No production
backup or restore drill has been executed** because production PostgreSQL is not
provisioned. Do not treat this document as proof of recoverability.
**Last updated:** 2026-12-09

## 1. What must be backed up

| Item | Location | Notes |
|---|---|---|
| PostgreSQL database | production `lurniqo` database | Primary persistence |
| Server configuration | `config/production.yaml` | Non-secret |
| Secrets | secret manager / root-owned file | Back up separately, encrypted |
| Flutter web build | `apps/lurniqo_flutter/build/web` | Rebuildable from source |
| Source revision | Git | Tag the deployed commit |
| Vendored Serverpod patch | `server/vendor/serverpod/` | Part of source |

Do **not** back up the embedded development database as production data. Do not
store backups in the repository.

## 2. Backup policy (proposed)

| Backup | Frequency | Retention | Destination |
|---|---|---|---|
| Full logical dump | Daily | 30 days | Encrypted disk + off-host tailnet copy |
| WAL / PITR archiving | Continuous | Provider/host capability | Encrypted storage |
| Pre-migration dump | Before every migration | 14 days | Encrypted storage |
| Restore test | Monthly | Records kept | Isolated database |

Use `pg_dump` custom format for logical backups so restore is selective and
verifiable. If the production PostgreSQL supports WAL archiving, configure
point-in-time recovery as well.

## 3. Create a backup

```bash
# Run as a user allowed to read the database. Prefer .pgpass or a service file
# over putting the password on the command line.
export PGPASSWORD="$(cat /run/secrets/lurniqo_db_password)"
pg_dump \
  --host=127.0.0.1 \
  --port=5432 \
  --username=lurniqo_server \
  --dbname=lurniqo \
  --format=custom \
  --file="/var/backups/lurniqo/lurniqo-$(date -u +%Y%m%dT%H%M%SZ).dump"
unset PGPASSWORD

# Verify the archive is readable.
pg_restore --list /var/backups/lurniqo/<file>.dump | head
```

Encrypt before leaving the host, for example with `age` or `gpg` using a key held
outside the database host. Record the SHA-256 checksum.

## 4. Restore to an isolated database (drill)

Never restore over the live database to test.

```bash
createdb --host=127.0.0.1 --username=lurniqo_server lurniqo_restore_test

pg_restore \
  --host=127.0.0.1 \
  --port=5432 \
  --username=lurniqo_server \
  --dbname=lurniqo_restore_test \
  --no-owner \
  --no-privileges \
  /var/backups/lurniqo/<file>.dump

psql --host=127.0.0.1 --username=lurniqo_server \
  --dbname=lurniqo_restore_test \
  --command='SELECT module, version FROM serverpod_migrations ORDER BY module;'
psql --host=127.0.0.1 --username=lurniqo_server \
  --dbname=lurniqo_restore_test \
  --command='SELECT count(*) FROM app_users; SELECT count(*) FROM catalogue_items;'
```

Then drop the drill database:

```bash
dropdb --host=127.0.0.1 --username=lurniqo_server lurniqo_restore_test
```

## 5. Point-in-time recovery

Exact steps depend on the production PostgreSQL topology and backup system. They
must be written only after that system is provisioned and tested. Do not invent
paths or commands.

## 6. Restore acceptance criteria

A restore is considered successful only when:

- [ ] The archive passes `pg_restore --list`.
- [ ] The restore completes without errors.
- [ ] `serverpod_migrations` shows the expected version.
- [ ] Table row counts are plausible and spot checks pass.
- [ ] The restored server starts against the restored database.
- [ ] `/livez` and `/readyz` return 200.
- [ ] A published catalogue item is readable through the public API.
- [ ] An authenticated call works (once identity is registered).
- [ ] The drill date, backup checksum and operator are recorded.

## 7. Recovery objectives (to be approved)

| Objective | Proposed target |
|---|---|
| RPO (max data loss) | 15 minutes with WAL archiving; 24 hours with daily dumps only |
| RTO (time to restore) | 1 hour for a single-host deployment |

These are proposals, not commitments. Update them after a measured drill.

## 8. Migration safety

Before applying a migration:

1. Take a pre-migration dump.
2. Review `migration.sql` and confirm the resulting schema equals
   `definition.sql`.
3. Confirm the change is backward compatible with the currently running version,
   or schedule downtime.
4. Apply in staging first.
5. Verify health and key queries.
6. Keep the dump until the new version is verified.

Serverpod applies pending migrations at startup when `applyMigrations: true`.
For production, decide whether to keep that or run migrations as a controlled
pre-start step.
