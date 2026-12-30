-- BIGCASH — schéma de départ Supabase/PostgreSQL
-- IMPORTANT : structure de développement uniquement. Aucune fonction de paiement n'est fournie.
-- À faire relire, compléter et tester par un développeur sécurité/backend avant tout usage réel.

create extension if not exists pgcrypto;

do $$ begin
  create type public.app_role as enum ('user','admin','super_admin');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.deposit_status as enum ('pending','proof_submitted','under_review','confirmed','rejected','cancelled');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.withdrawal_status as enum ('requested','reserved','approved','processing','paid','rejected','failed','cancelled');
exception when duplicate_object then null; end $$;
do $$ begin
  create type public.investment_status as enum ('active','matured_pending_review','settlement_processing','settled','cancelled','disputed');
exception when duplicate_object then null; end $$;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete restrict,
  display_name text,
  phone_e164 text,
  account_status text not null default 'active' check (account_status in ('active','suspended','closed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete restrict,
  role public.app_role not null default 'user',
  created_by uuid references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  primary key(user_id, role)
);

create table if not exists public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  device_label text,
  last_seen_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.offers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  principal_xaf bigint not null check (principal_xaf > 0),
  duration_days integer not null check (duration_days > 0),
  terms_version text not null,
  illustrative_return_xaf bigint,
  enabled boolean not null default false,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.wallets (
  user_id uuid primary key references auth.users(id) on delete restrict,
  currency char(3) not null default 'XAF' check (currency = 'XAF'),
  -- Le solde affiché doit être calculé depuis le ledger ou maintenu exclusivement par une fonction serveur atomique.
  created_at timestamptz not null default now()
);

create table if not exists public.deposits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  amount_xaf bigint not null check (amount_xaf > 0),
  provider text not null check (provider in ('orange_money','mtn_momo','bank','other')),
  provider_reference text,
  user_reference text,
  proof_storage_key text,
  status public.deposit_status not null default 'pending',
  verified_by uuid references auth.users(id) on delete restrict,
  verified_at timestamptz,
  rejection_reason text,
  created_at timestamptz not null default now(),
  settled_at timestamptz,
  unique(provider, provider_reference)
);

create table if not exists public.withdrawals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  amount_xaf bigint not null check (amount_xaf > 0),
  destination_token text not null,
  provider text not null check (provider in ('orange_money','mtn_momo','bank','other')),
  status public.withdrawal_status not null default 'requested',
  requested_at timestamptz not null default now(),
  approved_by uuid references auth.users(id) on delete restrict,
  approved_at timestamptz,
  paid_by uuid references auth.users(id) on delete restrict,
  paid_at timestamptz,
  provider_reference text,
  failure_reason text,
  created_at timestamptz not null default now(),
  unique(provider, provider_reference)
);

create table if not exists public.investments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  offer_id uuid references public.offers(id) on delete restrict,
  principal_xaf bigint not null check (principal_xaf > 0),
  started_at timestamptz not null default now(),
  due_at timestamptz not null,
  status public.investment_status not null default 'active',
  actual_settlement_xaf bigint,
  settlement_reference text,
  settled_by uuid references auth.users(id) on delete restrict,
  settled_at timestamptz,
  terms_snapshot jsonb not null default '{}'::jsonb,
  check (due_at > started_at),
  check (actual_settlement_xaf is null or actual_settlement_xaf >= 0)
);

create table if not exists public.ledger_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  operation_type text not null check (operation_type in ('deposit','withdrawal_reserve','withdrawal_release','withdrawal_paid','investment_lock','investment_release','investment_settlement','referral_reward','wheel_reward','refund','adjustment')),
  operation_id uuid not null,
  entry_key text not null unique,
  debit_xaf bigint not null default 0 check (debit_xaf >= 0),
  credit_xaf bigint not null default 0 check (credit_xaf >= 0),
  currency char(3) not null default 'XAF' check (currency = 'XAF'),
  description text,
  created_by uuid references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  check ((debit_xaf > 0 and credit_xaf = 0) or (credit_xaf > 0 and debit_xaf = 0))
);
create index if not exists ledger_entries_user_created_idx on public.ledger_entries(user_id, created_at desc);

create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  referrer_id uuid not null references auth.users(id) on delete restrict,
  referred_user_id uuid not null unique references auth.users(id) on delete restrict,
  referral_code text not null,
  linked_at timestamptz not null default now(),
  first_referrer_investment_base_xaf bigint check (first_referrer_investment_base_xaf > 0),
  check (referrer_id <> referred_user_id)
);

create table if not exists public.referral_rewards (
  id uuid primary key default gen_random_uuid(),
  referral_id uuid not null references public.referrals(id) on delete restrict,
  stage text not null check (stage in ('registration_5pct','first_operation_10pct')),
  percentage numeric(5,2) not null check (percentage in (5,10)),
  base_amount_xaf bigint not null check (base_amount_xaf > 0),
  amount_xaf bigint not null check (amount_xaf >= 0),
  status text not null default 'pending' check (status in ('pending','verified','credited','rejected')),
  credited_at timestamptz,
  created_at timestamptz not null default now(),
  unique(referral_id, stage)
);

create table if not exists public.vip_requests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  message text,
  status text not null default 'pending' check (status in ('pending','approved','rejected','revoked')),
  reviewed_by uuid references auth.users(id) on delete restrict,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.payment_proofs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete restrict,
  amount_xaf bigint not null check (amount_xaf > 0),
  paid_at timestamptz not null,
  method text not null,
  masked_reference text,
  private_media_key text not null,
  public_media_key text,
  verified_by uuid references auth.users(id) on delete restrict,
  verified_at timestamptz,
  consent_at timestamptz,
  published_at timestamptz,
  status text not null default 'private_pending' check (status in ('private_pending','verified_private','published','unpublished','rejected')),
  created_at timestamptz not null default now(),
  check (status <> 'published' or (verified_at is not null and consent_at is not null and public_media_key is not null))
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete restrict,
  notification_type text not null,
  title text not null,
  body text not null,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete restrict,
  action text not null,
  target_type text not null,
  target_id text not null,
  before_data jsonb,
  after_data jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.financial_reconciliation (
  id uuid primary key default gen_random_uuid(),
  period_start timestamptz not null,
  period_end timestamptz not null,
  provider text not null,
  deposits_total_xaf bigint not null default 0,
  payouts_total_xaf bigint not null default 0,
  fees_total_xaf bigint not null default 0,
  variance_xaf bigint not null default 0,
  reviewed_by uuid references auth.users(id) on delete restrict,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  check (period_end > period_start)
);

-- RLS activée sans politique permissive : accès refusé par défaut jusqu'à création
-- et audit de politiques explicites + fonctions serveur. Ne pas ajouter de policy
-- "allow all" pour accélérer les tests.
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.devices enable row level security;
alter table public.offers enable row level security;
alter table public.wallets enable row level security;
alter table public.deposits enable row level security;
alter table public.withdrawals enable row level security;
alter table public.investments enable row level security;
alter table public.ledger_entries enable row level security;
alter table public.referrals enable row level security;
alter table public.referral_rewards enable row level security;
alter table public.vip_requests enable row level security;
alter table public.payment_proofs enable row level security;
alter table public.notifications enable row level security;
alter table public.audit_log enable row level security;
alter table public.financial_reconciliation enable row level security;

-- À développer avant toute utilisation : fonctions transactionnelles sécurisées
-- pour dépôt confirmé, réservation/libération de retrait, paiement de retrait,
-- blocage/règlement d'investissement, récompenses et roue côté serveur.
-- Interdire UPDATE/DELETE du ledger et de l'audit pour les rôles applicatifs.
