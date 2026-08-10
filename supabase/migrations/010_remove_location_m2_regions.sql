-- Remove the retired location-based m2 comparison feature.

do $$
begin
  if exists (
    select 1
      from cron.job
     where jobname = 'ingest-tcmb-monthly'
  ) then
    perform cron.unschedule('ingest-tcmb-monthly');
  end if;
exception
  when undefined_table or invalid_schema_name then null;
end
$$;

drop function if exists public.region_snapshot(integer);
drop function if exists public.nearest_region(numeric, numeric, text);

drop table if exists public.region_estimates cascade;
drop table if exists public.region_metrics cascade;
drop table if exists public.regions cascade;
drop table if exists public.ingest_runs cascade;
