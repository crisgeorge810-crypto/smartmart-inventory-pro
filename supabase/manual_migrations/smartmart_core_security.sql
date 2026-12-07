-- SmartMart-only core schema and server-side access controls.
-- Does not alter Hotel Manager Pro objects or existing localStorage data.
-- Existing smartmart_devices, smartmart_backups and storage bucket are intentionally untouched.

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;

create table if not exists public.smartmart_stores (
  id uuid primary key default gen_random_uuid(),
  store_name text not null check (length(trim(store_name)) between 1 and 120),
  owner_user_id uuid not null references auth.users(id) on delete restrict,
  currency_code text not null default 'NGN' check (currency_code ~ '^[A-Z]{3}$'),
  timezone text not null default 'Africa/Lagos',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (id, owner_user_id)
);

create table if not exists public.smartmart_memberships (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete restrict,
  role text not null check (role in ('owner','manager','cashier')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id, user_id),
  unique (store_id, id)
);

create table if not exists public.smartmart_member_permissions (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  user_id uuid not null,
  permission_key text not null check (permission_key in (
    'receive_stock','record_expenses','change_prices','stocktake_adjust',
    'manage_suppliers','export_reports','view_all_sales','manage_products'
  )),
  allowed boolean not null,
  updated_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now(),
  foreign key (store_id, user_id) references public.smartmart_memberships(store_id, user_id) on delete cascade,
  unique (store_id, user_id, permission_key)
);

create table if not exists public.smartmart_products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  product_name text not null check (length(trim(product_name)) between 1 and 180),
  brand text,
  category text,
  unit text not null default 'piece',
  barcode text,
  sku text,
  has_barcode boolean not null default true,
  is_active boolean not null default true,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id, id),
  unique (store_id, barcode),
  unique (store_id, sku)
);

create table if not exists public.smartmart_product_prices (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  product_id uuid not null,
  cost_price numeric(14,2) not null default 0 check (cost_price >= 0),
  selling_price numeric(14,2) not null default 0 check (selling_price >= 0),
  effective_from timestamptz not null default now(),
  updated_by uuid not null references auth.users(id) on delete restrict,
  updated_at timestamptz not null default now(),
  foreign key (store_id, product_id) references public.smartmart_products(store_id, id) on delete cascade,
  unique (store_id, product_id)
);

create table if not exists public.smartmart_suppliers (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  supplier_name text not null check (length(trim(supplier_name)) between 1 and 180),
  phone text,
  email text,
  address text,
  notes text,
  is_active boolean not null default true,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (store_id, id)
);

create table if not exists public.smartmart_sales (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  receipt_number text not null,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  subtotal numeric(14,2) not null default 0 check (subtotal >= 0),
  discount numeric(14,2) not null default 0 check (discount >= 0),
  total numeric(14,2) not null default 0 check (total >= 0),
  payment_method text,
  status text not null default 'completed' check (status in ('completed','void_pending','voided','refunded')),
  sold_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (store_id, id),
  unique (store_id, receipt_number)
);

create table if not exists public.smartmart_sale_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  sale_id uuid not null,
  product_id uuid not null,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  product_name_snapshot text not null,
  quantity numeric(14,3) not null check (quantity > 0),
  unit_price numeric(14,2) not null check (unit_price >= 0),
  line_total numeric(14,2) not null check (line_total >= 0),
  created_at timestamptz not null default now(),
  foreign key (store_id, sale_id) references public.smartmart_sales(store_id, id) on delete restrict,
  foreign key (store_id, product_id) references public.smartmart_products(store_id, id) on delete restrict
);

create table if not exists public.smartmart_receivings (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  supplier_id uuid,
  delivery_reference text,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  total_cost numeric(14,2) not null default 0 check (total_cost >= 0),
  notes text,
  received_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (store_id, id),
  foreign key (store_id, supplier_id) references public.smartmart_suppliers(store_id, id) on delete restrict
);

create table if not exists public.smartmart_receiving_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  receiving_id uuid not null,
  product_id uuid not null,
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  quantity numeric(14,3) not null check (quantity > 0),
  unit_cost numeric(14,2) not null check (unit_cost >= 0),
  line_total numeric(14,2) not null check (line_total >= 0),
  created_at timestamptz not null default now(),
  foreign key (store_id, receiving_id) references public.smartmart_receivings(store_id, id) on delete restrict,
  foreign key (store_id, product_id) references public.smartmart_products(store_id, id) on delete restrict
);

create table if not exists public.smartmart_expenses (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  description text not null check (length(trim(description)) between 1 and 240),
  category text,
  amount numeric(14,2) not null check (amount > 0),
  recorded_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  recorded_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (store_id, id)
);

create table if not exists public.smartmart_stock_movements (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  product_id uuid not null,
  movement_type text not null check (movement_type in ('opening','receiving','sale','return','adjustment','void')),
  quantity_delta numeric(14,3) not null check (quantity_delta <> 0),
  source_type text,
  source_id uuid,
  operation_id uuid not null,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  foreign key (store_id, product_id) references public.smartmart_products(store_id, id) on delete restrict,
  unique (store_id, operation_id)
);

create table if not exists public.smartmart_stocktakes (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  status text not null default 'draft' check (status in ('draft','submitted','approved','rejected')),
  created_by uuid not null references auth.users(id) on delete restrict default auth.uid(),
  reviewed_by uuid references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  notes text,
  unique (store_id, id)
);

create table if not exists public.smartmart_stocktake_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null,
  stocktake_id uuid not null,
  product_id uuid not null,
  system_quantity numeric(14,3) not null,
  counted_quantity numeric(14,3) not null check (counted_quantity >= 0),
  variance numeric(14,3) generated always as (counted_quantity - system_quantity) stored,
  created_at timestamptz not null default now(),
  foreign key (store_id, stocktake_id) references public.smartmart_stocktakes(store_id, id) on delete cascade,
  foreign key (store_id, product_id) references public.smartmart_products(store_id, id) on delete restrict,
  unique (stocktake_id, product_id)
);

create table if not exists public.smartmart_audit_logs (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.smartmart_stores(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  record_type text,
  record_id uuid,
  request_id uuid,
  safe_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.smartmart_recovery_codes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  code_hash text not null,
  created_at timestamptz not null default now(),
  used_at timestamptz
);

create index if not exists smartmart_memberships_user_store_idx on public.smartmart_memberships(user_id, store_id) where is_active;
create index if not exists smartmart_products_store_name_idx on public.smartmart_products(store_id, product_name);
create index if not exists smartmart_products_store_barcode_idx on public.smartmart_products(store_id, barcode);
create index if not exists smartmart_sales_store_sold_at_idx on public.smartmart_sales(store_id, sold_at desc);
create index if not exists smartmart_sales_store_actor_idx on public.smartmart_sales(store_id, created_by, sold_at desc);
create index if not exists smartmart_receivings_store_received_idx on public.smartmart_receivings(store_id, received_at desc);
create index if not exists smartmart_expenses_store_recorded_idx on public.smartmart_expenses(store_id, recorded_at desc);
create index if not exists smartmart_stock_movements_store_product_idx on public.smartmart_stock_movements(store_id, product_id, created_at desc);
create index if not exists smartmart_audit_logs_store_created_idx on public.smartmart_audit_logs(store_id, created_at desc);

create or replace function private.smartmart_is_member(p_store_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.smartmart_memberships m
    where m.store_id = p_store_id and m.user_id = auth.uid() and m.is_active
  );
$$;

create or replace function private.smartmart_has_role(p_store_id uuid, p_roles text[])
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and exists (
    select 1 from public.smartmart_memberships m
    where m.store_id = p_store_id and m.user_id = auth.uid()
      and m.is_active and m.role = any(p_roles)
  );
$$;

create or replace function private.smartmart_has_permission(p_store_id uuid, p_permission text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select auth.uid() is not null and (
    exists (
      select 1 from public.smartmart_memberships m
      where m.store_id = p_store_id and m.user_id = auth.uid()
        and m.is_active and m.role = 'owner'
    )
    or coalesce(
      (select p.allowed from public.smartmart_member_permissions p
       where p.store_id = p_store_id and p.user_id = auth.uid()
         and p.permission_key = p_permission),
      exists (
        select 1 from public.smartmart_memberships m
        where m.store_id = p_store_id and m.user_id = auth.uid()
          and m.is_active
          and (
            (p_permission in ('receive_stock','record_expenses','manage_products','manage_suppliers','stocktake_adjust') and m.role = 'manager')
            or (p_permission = 'pos_checkout' and m.role in ('manager','cashier'))
            or (p_permission in ('change_prices','export_reports','view_all_sales') and m.role = 'manager' and p_permission = 'export_reports')
          )
      )
    )
  );
$$;

revoke all on all functions in schema private from public, anon;
grant execute on function private.smartmart_is_member(uuid) to authenticated;
grant execute on function private.smartmart_has_role(uuid,text[]) to authenticated;
grant execute on function private.smartmart_has_permission(uuid,text) to authenticated;

create or replace function public.smartmart_create_store(p_store_name text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_store_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;
  if p_store_name is null or length(trim(p_store_name)) not between 1 and 120 then
    raise exception 'Store name must be between 1 and 120 characters';
  end if;

  insert into public.smartmart_stores(store_name, owner_user_id)
  values (trim(p_store_name), v_user_id)
  returning id into v_store_id;

  insert into public.smartmart_memberships(store_id, user_id, role)
  values (v_store_id, v_user_id, 'owner');

  return v_store_id;
end;
$$;

revoke all on function public.smartmart_create_store(text) from public, anon;
grant execute on function public.smartmart_create_store(text) to authenticated;

alter table public.smartmart_stores enable row level security;
alter table public.smartmart_memberships enable row level security;
alter table public.smartmart_member_permissions enable row level security;
alter table public.smartmart_products enable row level security;
alter table public.smartmart_product_prices enable row level security;
alter table public.smartmart_suppliers enable row level security;
alter table public.smartmart_sales enable row level security;
alter table public.smartmart_sale_items enable row level security;
alter table public.smartmart_receivings enable row level security;
alter table public.smartmart_receiving_items enable row level security;
alter table public.smartmart_expenses enable row level security;
alter table public.smartmart_stock_movements enable row level security;
alter table public.smartmart_stocktakes enable row level security;
alter table public.smartmart_stocktake_items enable row level security;
alter table public.smartmart_audit_logs enable row level security;
alter table public.smartmart_recovery_codes enable row level security;

create policy smartmart_stores_select_member on public.smartmart_stores
for select to authenticated using (private.smartmart_is_member(id));
create policy smartmart_stores_update_owner on public.smartmart_stores
for update to authenticated using (private.smartmart_has_role(id, array['owner']))
with check (private.smartmart_has_role(id, array['owner']));

create policy smartmart_memberships_select_self_or_owner on public.smartmart_memberships
for select to authenticated using (
  user_id = (select auth.uid()) or private.smartmart_has_role(store_id, array['owner'])
);
create policy smartmart_memberships_owner_insert on public.smartmart_memberships
for insert to authenticated with check (private.smartmart_has_role(store_id, array['owner']));
create policy smartmart_memberships_owner_update on public.smartmart_memberships
for update to authenticated using (private.smartmart_has_role(store_id, array['owner']))
with check (private.smartmart_has_role(store_id, array['owner']));
create policy smartmart_memberships_owner_delete on public.smartmart_memberships
for delete to authenticated using (private.smartmart_has_role(store_id, array['owner']));

create policy smartmart_permissions_select_self_or_owner on public.smartmart_member_permissions
for select to authenticated using (
  user_id = (select auth.uid()) or private.smartmart_has_role(store_id, array['owner'])
);
create policy smartmart_permissions_owner_insert on public.smartmart_member_permissions
for insert to authenticated with check (private.smartmart_has_role(store_id, array['owner']));
create policy smartmart_permissions_owner_update on public.smartmart_member_permissions
for update to authenticated using (private.smartmart_has_role(store_id, array['owner']))
with check (private.smartmart_has_role(store_id, array['owner']));
create policy smartmart_permissions_owner_delete on public.smartmart_member_permissions
for delete to authenticated using (private.smartmart_has_role(store_id, array['owner']));

create policy smartmart_products_select_member on public.smartmart_products
for select to authenticated using (private.smartmart_is_member(store_id));
create policy smartmart_products_insert_manager on public.smartmart_products
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'manage_products') and created_by = (select auth.uid())
);
create policy smartmart_products_update_manager on public.smartmart_products
for update to authenticated using (private.smartmart_has_permission(store_id, 'manage_products'))
with check (private.smartmart_has_permission(store_id, 'manage_products'));

create policy smartmart_prices_select_member on public.smartmart_product_prices
for select to authenticated using (private.smartmart_is_member(store_id));

create policy smartmart_suppliers_select_member on public.smartmart_suppliers
for select to authenticated using (private.smartmart_is_member(store_id));
create policy smartmart_suppliers_insert_manager on public.smartmart_suppliers
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'manage_suppliers') and created_by = (select auth.uid())
);
create policy smartmart_suppliers_update_manager on public.smartmart_suppliers
for update to authenticated using (private.smartmart_has_permission(store_id, 'manage_suppliers'))
with check (private.smartmart_has_permission(store_id, 'manage_suppliers'));

create policy smartmart_sales_select_role_scope on public.smartmart_sales
for select to authenticated using (
  private.smartmart_has_role(store_id, array['owner','manager'])
  or (created_by = (select auth.uid()) and private.smartmart_is_member(store_id))
  or private.smartmart_has_permission(store_id, 'view_all_sales')
);
create policy smartmart_sales_insert_pos on public.smartmart_sales
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'pos_checkout') and created_by = (select auth.uid())
);

create policy smartmart_sale_items_select_role_scope on public.smartmart_sale_items
for select to authenticated using (
  private.smartmart_has_role(store_id, array['owner','manager'])
  or (created_by = (select auth.uid()) and private.smartmart_is_member(store_id))
  or private.smartmart_has_permission(store_id, 'view_all_sales')
);
create policy smartmart_sale_items_insert_pos on public.smartmart_sale_items
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'pos_checkout') and created_by = (select auth.uid())
  and exists (
    select 1 from public.smartmart_sales s
    where s.id = sale_id and s.store_id = store_id and s.created_by = (select auth.uid())
  )
);

create policy smartmart_receivings_select_manager on public.smartmart_receivings
for select to authenticated using (private.smartmart_has_role(store_id, array['owner','manager']));
create policy smartmart_receivings_insert_manager on public.smartmart_receivings
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'receive_stock') and created_by = (select auth.uid())
);
create policy smartmart_receiving_items_select_manager on public.smartmart_receiving_items
for select to authenticated using (private.smartmart_has_role(store_id, array['owner','manager']));
create policy smartmart_receiving_items_insert_manager on public.smartmart_receiving_items
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'receive_stock') and created_by = (select auth.uid())
);

create policy smartmart_expenses_select_manager on public.smartmart_expenses
for select to authenticated using (private.smartmart_has_role(store_id, array['owner','manager']));
create policy smartmart_expenses_insert_manager on public.smartmart_expenses
for insert to authenticated with check (
  private.smartmart_has_permission(store_id, 'record_expenses') and recorded_by = (select auth.uid())
);

create policy smartmart_stock_movements_select_member on public.smartmart_stock_movements
for select to authenticated using (private.smartmart_is_member(store_id));

create policy smartmart_stocktakes_select_manager on public.smartmart_stocktakes
for select to authenticated using (private.smartmart_has_role(store_id, array['owner','manager']));
create policy smartmart_stocktakes_insert_manager on public.smartmart_stocktakes
for insert to authenticated with check (
  private.smartmart_has_role(store_id, array['owner','manager']) and created_by = (select auth.uid())
);
create policy smartmart_stocktake_items_select_manager on public.smartmart_stocktake_items
for select to authenticated using (private.smartmart_has_role(store_id, array['owner','manager']));

create policy smartmart_audit_select_owner on public.smartmart_audit_logs
for select to authenticated using (private.smartmart_has_role(store_id, array['owner']));
-- Audit writes and recovery-code access are deliberately withheld from client roles.
-- These tables will be written/read only through trusted server-side workflows.

grant select, update on public.smartmart_stores to authenticated;
grant select, insert, update, delete on public.smartmart_memberships to authenticated;
grant select, insert, update, delete on public.smartmart_member_permissions to authenticated;
grant select, insert, update on public.smartmart_products to authenticated;
grant select on public.smartmart_product_prices to authenticated;
grant select, insert, update on public.smartmart_suppliers to authenticated;
grant select, insert on public.smartmart_sales to authenticated;
grant select, insert on public.smartmart_sale_items to authenticated;
grant select, insert on public.smartmart_receivings to authenticated;
grant select, insert on public.smartmart_receiving_items to authenticated;
grant select, insert on public.smartmart_expenses to authenticated;
grant select on public.smartmart_stock_movements to authenticated;
grant select, insert on public.smartmart_stocktakes to authenticated;
grant select on public.smartmart_stocktake_items to authenticated;
grant select on public.smartmart_audit_logs to authenticated;

-- No grants to anon. The recovery-code table receives no client grants.
