-- SmartMart read-only schema inventory
-- SAFE: SELECT statements only. This script does not create, alter, or delete objects.
-- Run in the Supabase SQL Editor only when ready to inspect the current project.
-- Review results before any migration. Do not share secrets or service-role keys.

-- 1) SmartMart-related tables and columns in public schema.
select
  table_schema,
  table_name,
  column_name,
  data_type,
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public'
  and table_name ilike 'smartmart_%'
order by table_name, ordinal_position;

-- 2) SmartMart-related tables and whether row-level security is enabled.
select
  n.nspname as schema_name,
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public'
  and c.relkind = 'r'
  and c.relname ilike 'smartmart_%'
order by c.relname;

-- 3) Policies on SmartMart-related public tables.
select
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
from pg_policies
where schemaname = 'public'
  and tablename ilike 'smartmart_%'
order by tablename, policyname;

-- 4) SmartMart-related functions (names and signatures only).
select
  n.nspname as schema_name,
  p.proname as function_name,
  pg_get_function_identity_arguments(p.oid) as arguments,
  pg_get_userbyid(p.proowner) as owner
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname ilike 'smartmart_%'
order by p.proname;

-- 5) Storage buckets whose name starts with smartmart.
select
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
from storage.buckets
where name ilike 'smartmart%'
order by name;

-- 6) Storage policies for SmartMart bucket objects.
select
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd,
  qual,
  with_check
from pg_policies
where schemaname = 'storage'
  and tablename = 'objects'
  and (
    coalesce(qual, '') ilike '%smartmart%'
    or coalesce(with_check, '') ilike '%smartmart%'
  )
order by policyname;

-- 7) SmartMart-related triggers on public tables.
select
  event_object_table as table_name,
  trigger_name,
  action_timing,
  event_manipulation,
  action_statement
from information_schema.triggers
where trigger_schema = 'public'
  and event_object_table ilike 'smartmart_%'
order by event_object_table, trigger_name;
