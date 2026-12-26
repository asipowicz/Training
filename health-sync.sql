-- Run once in the My Training Supabase SQL editor. Safe to rerun.
begin;
create schema if not exists training_private;
revoke all on schema training_private from public, anon, authenticated;
create table if not exists training_private.health_devices (
 owner_id uuid primary key references auth.users(id) on delete cascade,
 fingerprint bytea not null unique
);
create table if not exists training_private.health_daily (
 owner_id uuid references auth.users(id) on delete cascade,
 day date not null, hrv numeric not null, pulse int not null, minutes int not null,
 received timestamptz not null default now(), primary key(owner_id,day)
);
alter table training_private.health_devices enable row level security;
alter table training_private.health_daily enable row level security;
revoke all on training_private.health_devices, training_private.health_daily from public, anon, authenticated;

-- Only signed-in owners can pair, revoke, erase or read their own records.
create or replace function training_private.training_health(action text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid(); secret text; readings jsonb;
begin
 if uid is null then raise exception 'Sign in required'; end if;
 case action
 when 'pair' then
  secret := replace(gen_random_uuid()::text || gen_random_uuid()::text,'-','');
  insert into training_private.health_devices(owner_id,fingerprint)
   values(uid,sha256(convert_to(secret,'UTF8')))
   on conflict(owner_id) do update set fingerprint=excluded.fingerprint;
  return jsonb_build_object('token',secret);
 when 'revoke' then
  delete from training_private.health_devices where owner_id=uid;
 when 'erase' then
  delete from training_private.health_devices where owner_id=uid;
  delete from training_private.health_daily where owner_id=uid;
 when 'read' then
  select coalesce(jsonb_agg(jsonb_build_object('day',day,'hrv',hrv,'restingHeartRate',pulse,
    'sleepMinutes',minutes,'importedAt',received) order by day desc),'[]'::jsonb)
  into readings from training_private.health_daily where owner_id=uid;
 else raise exception 'Invalid action';
 end case;
 return jsonb_build_object('paired',exists(select 1 from training_private.health_devices where owner_id=uid),'days',readings);
end $$;
revoke all on function training_private.training_health(text) from public,anon,authenticated;
grant execute on function training_private.training_health(text) to authenticated;

-- A device can only write its owner's readings for today's date in Buffalo.
create or replace function training_private.training_health_import(device_key text, readings text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare uid uuid; v text[]; h numeric; r numeric; m numeric;
 d date := (now() at time zone 'America/New_York')::date;
begin
 if device_key is null or length(device_key)<>64 then raise exception 'Invalid device'; end if;
 select owner_id into uid from training_private.health_devices
  where fingerprint=sha256(convert_to(device_key,'UTF8')) for share;
 if uid is null then raise exception 'Invalid device'; end if;
 if readings is null or length(readings)>100 or readings !~ '^[[:space:]]*[0-9]+([.][0-9]+)?[[:space:]]*[|,;][[:space:]]*[0-9]+([.][0-9]+)?[[:space:]]*[|,;][[:space:]]*[0-9]+([.][0-9]+)?[[:space:]]*$'
 then raise exception 'Invalid readings'; end if;
 v:=regexp_split_to_array(readings,'[|,;]');
 h:=v[1]::numeric; r:=v[2]::numeric; m:=v[3]::numeric;
 if h<=0 or h>500 or r<25 or r>200 or m<0 or m>1440 then raise exception 'Invalid readings'; end if;
 insert into training_private.health_daily(owner_id,day,hrv,pulse,minutes)
 values(uid,d,round(h,1),round(r),round(m))
 on conflict(owner_id,day) do update set hrv=excluded.hrv,pulse=excluded.pulse,
 minutes=excluded.minutes,received=excluded.received;
 return jsonb_build_object('saved',true,'day',d);
end $$;
revoke all on function training_private.training_health_import(text,text) from public,anon,authenticated;
grant execute on function training_private.training_health_import(text,text) to anon;
-- Only invoker wrappers are exposed to the Data API.
grant usage on schema training_private to authenticated,anon;
create or replace function public.training_health(action text)
returns jsonb language sql security invoker set search_path = '' as $$
 select training_private.training_health($1)
$$;
create or replace function public.training_health_import(device_key text,readings text)
returns jsonb language sql security invoker set search_path = '' as $$
 select training_private.training_health_import($1,$2)
$$;
revoke all on function public.training_health(text) from public,anon,authenticated;
revoke all on function public.training_health_import(text,text) from public,anon,authenticated;
grant execute on function public.training_health(text) to authenticated;
grant execute on function public.training_health_import(text,text) to anon;
notify pgrst,'reload schema';
commit;
