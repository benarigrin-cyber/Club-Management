-- COFFEE CO: campaign drafts table
create table if not exists public.marketing_campaigns (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  message text not null,
  audience text not null default 'all_consented' check (audience in ('all_consented')),
  status text not null default 'draft' check (status in ('draft')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.marketing_campaigns enable row level security;

drop policy if exists "Admins can manage marketing campaigns" on public.marketing_campaigns;
create policy "Admins can manage marketing campaigns"
on public.marketing_campaigns
for all
to authenticated
using (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
)
with check (
  exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin')
);

grant select, insert, update, delete on public.marketing_campaigns to authenticated;
