# Sonarr PostgreSQL cutover

Sonarr uses `sonarr_main` and `sonarr_log` on the central CNPG cluster. Its
connection strings require TLS, but `SSL Mode=Require` does not verify the
server certificate or hostname. CA and hostname verification succeeded in a
separate in-cluster PostgreSQL client test; it has not been enabled or tested
in Sonarr's driver. Database logging remains disabled.

The 2026-12-14 cutover imported a quiesced SQLite snapshot via an isolated
PostgreSQL 18 database and restored it into the empty central database. All 41
table counts and 40 sequences were checked. The encrypted pre-cutover config
archive is retained at `/tmp/opencode/sonarr-phase4/config-final.tar.age`;
the original config PVC and SQLite files remain in place. Sonarr's own backups
do not include PostgreSQL.

To roll back, stop Sonarr and its automation first. The retained SQLite data
does not include writes made after cutover: preserve or replay them, or obtain
explicit acceptance of their loss, before reverting the connection settings.
