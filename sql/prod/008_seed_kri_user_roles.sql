-- Production role seed for rco_prod.kri_app.kri_user_roles.
-- Cross-matched against the UAT role table (dg_dev.sandbox.kri_user_roles) and
-- dba_prod.data_eng.databricks_group_users_view:
--   * aws-databricks-rco     -> ADMIN  (no onboarded UAT user is in this group)
--   * aws-databricks-datagov -> MAKER  (department carried over from UAT)
-- mar.abana@paymaya.com and svc.rco-kri@paymaya.com are BOOTSTRAP_ADMINS in
-- config/user_roles.py, so they are intentionally not listed here.
-- Safe to re-run: existing rows are left untouched.
MERGE INTO rco_prod.kri_app.kri_user_roles AS target
USING (
    SELECT * FROM VALUES
        ('revylen.asilo@paymaya.com', 'MAKER', 'MSME Business')
    AS s(user_email, role, department)
) AS source
ON target.user_email = source.user_email
WHEN NOT MATCHED THEN INSERT (user_email, role, department, assigned_by, assigned_at)
VALUES (source.user_email, source.role, source.department, current_user(), current_timestamp());
