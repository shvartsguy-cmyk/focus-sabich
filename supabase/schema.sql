-- The menu table for the site. Run this file first, then seed.sql.
-- Safe to run again: every statement checks what already exists.

-- 1. The table. One row per dish.
create table if not exists public.menu_items (
  id          bigint generated always as identity primary key,
  name        text    not null,                -- the dish name, shown on the site
  description text,                            -- one short line under the name
  price       numeric(8, 2) not null,          -- in shekels, shown as ₪32
  category    text    not null,                -- סביחים, תוספות or שתייה
  available   boolean not null default true,   -- false hides the dish from the site
  image       text,                            -- a path like /dishes/sabich-classic.webp, or empty
  sort_order  integer not null default 0       -- the order inside the category
);

-- 1b. The price rule: every dish costs more than 0. The database itself refuses a price of 0
--     or less, whoever writes it (the site, Michal's form in n8n or the SQL Editor).
--     Dropped and added again, so running this file twice gives the same single rule.
alter table public.menu_items drop constraint if exists menu_items_price_positive;
alter table public.menu_items add constraint menu_items_price_positive check (price > 0);

-- 2. Row Level Security: with RLS on, nobody reaches a row unless a policy allows it.
alter table public.menu_items enable row level security;

-- 3. Privileges. The site reads with the publishable key, which acts as the anon role
--    (or authenticated, for a signed-in visitor). Those two may only read.
--    Some projects grant every privilege on new tables automatically and some grant none,
--    so this sets the exact list either way.
revoke all on table public.menu_items from anon, authenticated;
grant select on table public.menu_items to anon, authenticated;

-- The secret key (server-side tools only, never the site) acts as service_role.
-- It skips RLS, but it still needs table privileges to change the menu.
grant select, insert, update, delete on table public.menu_items to service_role;

-- 4. The one policy: everyone may read the menu. There are no write policies,
--    so the publishable key can never change a price.
drop policy if exists "Anyone can read the menu" on public.menu_items;
create policy "Anyone can read the menu"
  on public.menu_items
  for select
  to anon, authenticated
  using (true);

-- 5. The change notice: a Database Webhook (https://supabase.com/docs/guides/database/webhooks).
--    After a price changes, Supabase POSTs the row (record and old_record) to the n8n workflow
--    "הודעה על שינוי מחיר בתפריט", which emails the owner the dish, the old price and the new price.
--    Needs Database Webhooks turned on once in the dashboard (the supabase_functions schema).
--    Dropped and created again, so running this file twice gives the same single trigger.
drop trigger if exists menu_items_price_changed on public.menu_items;
create trigger menu_items_price_changed
  after update on public.menu_items
  for each row
  when (old.price is distinct from new.price)
  execute function supabase_functions.http_request(
    'https://guy1023.app.n8n.cloud/webhook/focus-sabich-price-changed',
    'POST',
    '{"Content-Type":"application/json"}',
    '{}',
    '5000'
  );
