-- Esquema inicial ilustrativo. Revisar antes de produção.
-- Aplicar RLS para user_id em todas as tabelas acessíveis ao cliente.
create extension if not exists pgcrypto;

create table if not exists financial_connections (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  provider_code text not null,
  institution_code text,
  institution_name text not null,
  connection_status text not null check (connection_status in
    ('pending','active','attention','expired','revoked','error')),
  last_synced_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists open_finance_consents (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references financial_connections(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  provider_consent_id text,
  scopes text[] not null default '{}',
  status text not null check (status in
    ('pending','active','expired','revoked','rejected')),
  granted_at timestamptz,
  expires_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists external_financial_accounts (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references financial_connections(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  external_account_id text not null,
  account_type text not null,
  currency char(3) not null default 'BRL',
  current_balance numeric(20,2),
  balance_as_of timestamptz,
  created_at timestamptz not null default now(),
  unique(connection_id, external_account_id)
);

create table if not exists imported_transactions (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references financial_connections(id) on delete cascade,
  external_account_id uuid not null references external_financial_accounts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  external_transaction_id text,
  transaction_date timestamptz not null,
  amount numeric(20,2) not null,
  currency char(3) not null default 'BRL',
  description text not null,
  normalized_description text,
  transaction_type text not null,
  status text not null default 'imported',
  raw_reference_hash text,
  created_at timestamptz not null default now(),
  unique(external_account_id, external_transaction_id)
);

create index if not exists idx_imported_transactions_user_date
  on imported_transactions(user_id, transaction_date desc);

create table if not exists synchronization_logs (
  id uuid primary key default gen_random_uuid(),
  connection_id uuid not null references financial_connections(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  result text not null check (result in ('running','success','partial','failed')),
  imported_count integer not null default 0,
  duplicate_count integer not null default 0,
  error_code text,
  created_at timestamptz not null default now()
);

-- Nunca guardar access tokens/refresh tokens em tabelas acessíveis ao cliente.
-- Tokens devem ficar em cofre/secret manager do backend, criptografados e com rotação.
-- Em produção: habilitar RLS, criar políticas por auth.uid(), grants mínimos,
-- trilha de auditoria e estratégia de retenção/exclusão compatível com LGPD.
