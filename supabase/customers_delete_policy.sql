-- COFFEE CO: allow admins to delete customer records
-- This policy only grants deletion to authenticated users whose profile role is admin.
alter table public.customers enable row level security;

drop policy if exists "Admins can delete customers" on public.customers;

create policy "Admins can delete customers"
on public.customers
for delete
to authenticated
using (
  exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'admin'
  )
);

grant delete on table public.customers to authenticated;

-- Restrictive guard: prevents any broader permissive policy from allowing staff deletion.
drop policy if exists "Only admins may delete customers" on public.customers;

create policy "Only admins may delete customers"
on public.customers
as restrictive
for delete
to authenticated
using (
  exists (
    select 1
    from public.profiles p
    where p.id = auth.uid()
      and p.role = 'admin'
  )
);
