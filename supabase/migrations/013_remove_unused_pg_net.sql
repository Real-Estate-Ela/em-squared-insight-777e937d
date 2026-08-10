-- pg_net was used by the retired TCMB cron job. DROP uses RESTRICT by
-- default: if an out-of-band database webhook still depends on it, this
-- migration fails safely instead of deleting that webhook with CASCADE.
drop extension if exists pg_net;
