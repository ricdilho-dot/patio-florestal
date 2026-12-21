-- Pátio Florestal — base isolada para a versão de parceiros
-- Executar somente no projeto Supabase da versão de parceiros.
-- Não altera patio_state, patio_members nem save_patio_state_v1 do aplicativo oficial.

create extension if not exists pgcrypto;

create table if not exists public.partner_patios (
  id uuid primary key default gen_random_uuid(),
  name text not null check (length(trim(name)) between 2 and 120),
  owner_user_id uuid not null references auth.users(id) on delete restrict,
  status text not null default 'trial' check (status in ('trial','active','suspended')),
  trial_started_at timestamptz not null default now(),
  trial_ends_at timestamptz not null default (now() + interval '30 days'),
  created_at timestamptz not null default now()
);

create table if not exists public.partner_memberships (
  patio_id uuid not null references public.partner_patios(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'admin' check (role in ('admin','operator')),
  created_at timestamptz not null default now(),
  primary key (patio_id, user_id)
);

create table if not exists public.partner_patio_state (
  patio_id uuid primary key references public.partner_patios(id) on delete cascade,
  version bigint not null default 0,
  data jsonb not null default '{"loads":[],"logs":[],"events":[],"exits":[],"edits":[],"nextLogNumber":1,"catalogs":{"species":[],"drivers":[],"suppliers":[]},"speciesPrices":{},"supplierBank":{}}'::jsonb,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

create index if not exists partner_memberships_user_idx
  on public.partner_memberships(user_id);

alter table public.partner_patios enable row level security;
alter table public.partner_memberships enable row level security;
alter table public.partner_patio_state enable row level security;

drop policy if exists partner_patios_read_member on public.partner_patios;
create policy partner_patios_read_member on public.partner_patios
  for select to authenticated
  using (exists (
    select 1 from public.partner_memberships m
    where m.patio_id = partner_patios.id and m.user_id = auth.uid()
  ));

drop policy if exists partner_memberships_read_self_or_copatios on public.partner_memberships;
create policy partner_memberships_read_self_or_copatios on public.partner_memberships
  for select to authenticated
  using (user_id = auth.uid() or exists (
    select 1 from public.partner_memberships mine
    where mine.patio_id = partner_memberships.patio_id and mine.user_id = auth.uid()
  ));

drop policy if exists partner_state_read_member on public.partner_patio_state;
create policy partner_state_read_member on public.partner_patio_state
  for select to authenticated
  using (exists (
    select 1 from public.partner_memberships m
    where m.patio_id = partner_patio_state.patio_id and m.user_id = auth.uid()
  ));

-- Cria um pátio e associa o usuário autenticado como administrador.
create or replace function public.create_partner_patio(p_name text)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_user uuid := auth.uid();
  v_patio uuid;
begin
  if v_user is null then
    raise exception 'É necessário entrar na conta antes de criar o pátio.';
  end if;
  if p_name is null or length(trim(p_name)) < 2 or length(trim(p_name)) > 120 then
    raise exception 'Informe um nome de pátio entre 2 e 120 caracteres.';
  end if;

  insert into public.partner_patios(name, owner_user_id)
  values (trim(p_name), v_user)
  returning id into v_patio;

  insert into public.partner_memberships(patio_id, user_id, role)
  values (v_patio, v_user, 'admin');

  insert into public.partner_patio_state(patio_id)
  values (v_patio);

  return v_patio;
end;
$$;

-- Gravação otimista: impede que dois celulares sobrescrevam silenciosamente
-- uma versão mais nova do mesmo pátio.
create or replace function public.save_partner_patio_state_v1(
  p_patio_id uuid,
  p_expected_version bigint,
  p_data jsonb
)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_current bigint;
  v_next bigint;
begin
  if auth.uid() is null then
    raise exception 'Sessão não autenticada.';
  end if;

  if not exists (
    select 1 from public.partner_memberships m
    where m.patio_id = p_patio_id and m.user_id = auth.uid()
  ) then
    raise exception 'Você não tem acesso a este pátio.';
  end if;

  if p_data is null or jsonb_typeof(p_data) <> 'object' then
    raise exception 'Dados do pátio inválidos.';
  end if;

  select version into v_current
  from public.partner_patio_state
  where patio_id = p_patio_id
  for update;

  if v_current is null then
    raise exception 'Pátio não encontrado.';
  end if;

  if v_current <> p_expected_version then
    return jsonb_build_object('ok', false, 'version', v_current);
  end if;

  v_next := v_current + 1;
  update public.partner_patio_state
  set data = p_data,
      version = v_next,
      updated_at = now(),
      updated_by = auth.uid()
  where patio_id = p_patio_id;

  return jsonb_build_object('ok', true, 'version', v_next);
end;
$$;

revoke all on function public.create_partner_patio(text) from public;
revoke all on function public.save_partner_patio_state_v1(uuid,bigint,jsonb) from public;
grant execute on function public.create_partner_patio(text) to authenticated;
grant execute on function public.save_partner_patio_state_v1(uuid,bigint,jsonb) to authenticated;

-- As tabelas não recebem gravações diretas do navegador.
revoke insert, update, delete on public.partner_patios from anon, authenticated;
revoke insert, update, delete on public.partner_memberships from anon, authenticated;
revoke insert, update, delete on public.partner_patio_state from anon, authenticated;
