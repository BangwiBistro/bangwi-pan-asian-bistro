create table if not exists public.pos_settings (
 restaurant_id text primary key references public.restaurants(id) on delete cascade,
 settings jsonb not null default '{"restaurant_name":"Bang''wi Pan Asian Bistro","default_gst":0,"currency":"INR","receipt_width":58}'::jsonb,
 updated_by uuid references auth.users(id) on delete set null,
 updated_at timestamptz not null default now()
);
alter table public.pos_settings enable row level security;
revoke all on public.pos_settings from anon;
grant select,insert,update on public.pos_settings to authenticated;
drop policy if exists "members read POS settings" on public.pos_settings;
create policy "members read POS settings" on public.pos_settings for select to authenticated
 using (private.bangwi_has_role(restaurant_id));
drop policy if exists "owners manage POS settings" on public.pos_settings;
create policy "owners manage POS settings" on public.pos_settings for all to authenticated
 using (private.bangwi_has_role(restaurant_id,array['owner','manager']))
 with check (private.bangwi_has_role(restaurant_id,array['owner','manager']));
insert into public.pos_settings(restaurant_id) values('bangwi-pan-asian-bistro') on conflict do nothing;

with legacy as (select data from public.restaurant_state where restaurant_id='bangwi-pan-asian-bistro'),
names as (
 select distinct trim(x->>'name') name,
 coalesce(nullif(x->>'employeeId',''),'LEG-'||upper(regexp_replace(trim(x->>'name'),'[^A-Za-z0-9]+','-','g'))) code,
 coalesce(nullif(x->>'designation',''),'Staff') designation,
 coalesce(nullif(x->>'department',''),'') department,
 coalesce(nullif(x->>'basic','')::numeric,0) basic_salary,
 coalesce(nullif(x->>'hra','')::numeric,0) hra,
 coalesce(nullif(x->>'allowance','')::numeric,0) allowance
 from legacy,lateral jsonb_array_elements(coalesce(data->'bw3_payroll','[]'::jsonb)) x
 union
 select distinct trim(x->>'name'),'LEG-'||upper(regexp_replace(trim(x->>'name'),'[^A-Za-z0-9]+','-','g')),'Staff','',0,0,0
 from legacy,lateral jsonb_array_elements(coalesce(data->'bw3_attendance','[]'::jsonb)) x
 where nullif(trim(x->>'name'),'') is not null
)
insert into public.pos_employees(restaurant_id,employee_code,name,designation,department,basic_salary,hra,allowance)
select 'bangwi-pan-asian-bistro',code,name,designation,department,basic_salary,hra,allowance from names
where name is not null on conflict(restaurant_id,employee_code) do nothing;

with legacy as (select data from public.restaurant_state where restaurant_id='bangwi-pan-asian-bistro')
insert into public.pos_attendance(restaurant_id,employee_id,attendance_date,status,remarks)
select 'bangwi-pan-asian-bistro',e.id,(x->>'date')::date,coalesce(x->>'status','Present'),nullif(x->>'note','')
from legacy,lateral jsonb_array_elements(coalesce(data->'bw3_attendance','[]'::jsonb)) x
join public.pos_employees e on e.restaurant_id='bangwi-pan-asian-bistro' and e.name=x->>'name'
where nullif(x->>'date','') is not null on conflict(employee_id,attendance_date) do nothing;

with legacy as (select data from public.restaurant_state where restaurant_id='bangwi-pan-asian-bistro')
insert into public.pos_payroll(restaurant_id,employee_id,payroll_month,paid_days,gross,pf,esi,tds,advance,deductions,net_payable,paid,balance)
select 'bangwi-pan-asian-bistro',e.id,x->>'month',coalesce((x->>'paidDays')::numeric,0),
coalesce((x->>'gross')::numeric,0),coalesce((x->>'pf')::numeric,0),coalesce((x->>'esi')::numeric,0),
coalesce((x->>'tds')::numeric,0),coalesce((x->>'advance')::numeric,0),coalesce((x->>'deductions')::numeric,0),
coalesce((x->>'net')::numeric,0),coalesce((x->>'paid')::numeric,0),coalesce((x->>'balance')::numeric,0)
from legacy,lateral jsonb_array_elements(coalesce(data->'bw3_payroll','[]'::jsonb)) x
join public.pos_employees e on e.restaurant_id='bangwi-pan-asian-bistro' and e.employee_code=x->>'employeeId'
where nullif(x->>'month','') is not null on conflict(employee_id,payroll_month) do nothing;
do $$ begin
 if not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='pos_settings') then
  alter publication supabase_realtime add table public.pos_settings;
 end if;
end $$;