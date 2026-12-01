-- Production role seed for rco_prod.kri_app.kri_user_roles.
-- Part 1: cross-match of the UAT role table (dg_dev.sandbox.kri_user_roles) against
--   dba_prod.data_eng.databricks_group_users_view:
--     * aws-databricks-rco     -> ADMIN  (no onboarded UAT user is in this group)
--     * aws-databricks-datagov -> MAKER  (department carried over from UAT)
--   Held for now (Data Governance department does not exist in prod lookups):
--     gilbert.lavides, loraine.castillo, melecio.valerio.
-- Part 2: UAT users in neither group, loaded with their UAT role and department as-is
--   (department stays NULL where it was NULL in UAT; a MAKER/CHECKER without a
--   department is blocked by the app until an ADMIN assigns one).
-- mar.abana@paymaya.com and svc.rco-kri@paymaya.com are BOOTSTRAP_ADMINS in
-- config/user_roles.py, so they are intentionally not listed here.
-- Safe to re-run: existing rows are left untouched.
MERGE INTO rco_prod.kri_app.kri_user_roles AS target
USING (
    SELECT * FROM VALUES
        ('revylen.asilo@paymaya.com',   'MAKER',   'MSME Business'),
        ('annjerica.dulay@paymaya.com', 'ADMIN',   CAST(NULL AS STRING)),
        ('frederick.pega@paymaya.com',  'ADMIN',   CAST(NULL AS STRING)),
        ('lawrence.ejorango@paymaya.com','ADMIN',  CAST(NULL AS STRING)),
        ('errol.austria@paymaya.com',   'CHECKER', 'People Group'),
        ('germaine.alferez@paymaya.com','CHECKER', 'Operational Risk'),
        ('junelle.bellido@paymaya.com', 'CHECKER', 'Operational Risk'),
        ('gilbert.valides@paymaya.com', 'MAKER',   CAST(NULL AS STRING)),
        ('john.lunar@paymaya.com',      'MAKER',   'Operational Risk'),
        ('roselle.ramos@paymaya.com',   'MAKER',   'Operational Risk')
    AS s(user_email, role, department)
) AS source
ON target.user_email = source.user_email
WHEN NOT MATCHED THEN INSERT (user_email, role, department, assigned_by, assigned_at)
VALUES (source.user_email, source.role, source.department, current_user(), current_timestamp());
