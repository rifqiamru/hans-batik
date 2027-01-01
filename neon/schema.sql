-- Run on new database after provisioning Neon Auth and Data API. Do not run on existing production database.\nCREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE public."profiles" (id uuid not null, full_name text not null default ''::text, is_owner boolean not null default false, created_at timestamp with time zone not null default now(), updated_at timestamp with time zone not null default now());

CREATE TABLE public."service_categories" (id uuid not null default gen_random_uuid(), name text not null, is_active boolean not null default true, sort_order integer not null default 0, created_at timestamp with time zone not null default now());

CREATE TABLE public."expense_categories" (id uuid not null default gen_random_uuid(), name text not null, is_active boolean not null default true, sort_order integer not null default 0, created_at timestamp with time zone not null default now());

CREATE TABLE public."app_settings" (id uuid not null default gen_random_uuid(), setting_key text not null, setting_value jsonb not null default '{}'::jsonb, updated_at timestamp with time zone not null default now());

CREATE TABLE public."invoice_counters" (prefix text not null, period text not null, last_number integer not null default 0, updated_at timestamp with time zone not null default now());

CREATE TABLE public."orders" (id uuid not null default gen_random_uuid(), invoice_number text not null, client_request_id uuid, transaction_date date not null default ((now() AT TIME ZONE 'Asia/Jakarta'::text))::date, customer_name text not null default ''::text, customer_phone text not null default ''::text, service_category_id uuid, description text not null default ''::text, shipping_address text not null default ''::text, courier text not null default ''::text, tracking_number text not null default ''::text, goods_total integer not null default 0, shipping_fee integer not null default 0, additional_fee integer not null default 0, additional_fee_is_revenue boolean not null default true, discount integer not null default 0, total_amount integer not null default 0, paid_amount integer not null default 0, remaining_amount integer not null default 0, sales_revenue integer not null default 0, trust_amount integer not null default 0, payment_method text not null default 'Tunai'::text, payment_status text not null default 'Belum Bayar'::text, order_status text not null default 'Pesanan'::text, notes text not null default ''::text, created_at timestamp with time zone not null default now(), updated_at timestamp with time zone not null default now());

CREATE TABLE public."order_items" (id uuid not null default gen_random_uuid(), order_id uuid not null, item_name text not null, quantity numeric(10,2) not null default 1, unit_price integer not null default 0, subtotal integer not null default 0, sort_order integer not null default 0, created_at timestamp with time zone not null default now(), discount integer not null default 0);

CREATE TABLE public."expenses" (id uuid not null default gen_random_uuid(), expense_date date not null default ((now() AT TIME ZONE 'Asia/Jakarta'::text))::date, category_id uuid not null, description text not null default ''::text, amount integer not null, payment_method text not null default 'Tunai'::text, notes text not null default ''::text, created_at timestamp with time zone not null default now(), updated_at timestamp with time zone not null default now());

ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_full_name_check" CHECK ((char_length(full_name) <= 120));

ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_pkey" PRIMARY KEY (id);

ALTER TABLE public."service_categories" ADD CONSTRAINT "service_categories_name_check" CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 60)));

ALTER TABLE public."service_categories" ADD CONSTRAINT "service_categories_pkey" PRIMARY KEY (id);

ALTER TABLE public."expense_categories" ADD CONSTRAINT "expense_categories_name_check" CHECK (((char_length(btrim(name)) >= 1) AND (char_length(btrim(name)) <= 60)));

ALTER TABLE public."expense_categories" ADD CONSTRAINT "expense_categories_pkey" PRIMARY KEY (id);

ALTER TABLE public."app_settings" ADD CONSTRAINT "app_settings_pkey" PRIMARY KEY (id);

ALTER TABLE public."app_settings" ADD CONSTRAINT "app_settings_setting_key_check" CHECK ((setting_key ~ '^[a-z_]{1,40}$'::text));

ALTER TABLE public."app_settings" ADD CONSTRAINT "app_settings_setting_key_key" UNIQUE (setting_key);

ALTER TABLE public."invoice_counters" ADD CONSTRAINT "invoice_counters_last_number_check" CHECK ((last_number >= 0));

ALTER TABLE public."invoice_counters" ADD CONSTRAINT "invoice_counters_period_check" CHECK ((period ~ '^[0-9]{4}$'::text));

ALTER TABLE public."invoice_counters" ADD CONSTRAINT "invoice_counters_pkey" PRIMARY KEY (prefix, period);

ALTER TABLE public."orders" ADD CONSTRAINT "orders_additional_fee_check" CHECK ((additional_fee >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_client_request_id_key" UNIQUE (client_request_id);

ALTER TABLE public."orders" ADD CONSTRAINT "orders_courier_check" CHECK ((char_length(courier) <= 60));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_customer_name_check" CHECK ((char_length(customer_name) <= 100));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_customer_phone_check" CHECK ((customer_phone ~ '^[0-9+]{0,20}$'::text));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_description_check" CHECK ((char_length(description) <= 500));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_discount_check" CHECK ((discount >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_goods_total_check" CHECK ((goods_total >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_invoice_number_key" UNIQUE (invoice_number);

ALTER TABLE public."orders" ADD CONSTRAINT "orders_notes_check" CHECK ((char_length(notes) <= 1000));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_order_status_check" CHECK ((order_status = ANY (ARRAY['Pesanan'::text, 'Diproses'::text, 'Dikirim'::text, 'Selesai'::text, 'Dibatalkan'::text])));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_paid_amount_check" CHECK ((paid_amount >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_payment_method_check" CHECK ((char_length(payment_method) <= 40));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_payment_status_check" CHECK ((payment_status = ANY (ARRAY['Belum Bayar'::text, 'DP'::text, 'Lunas'::text])));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_pkey" PRIMARY KEY (id);

ALTER TABLE public."orders" ADD CONSTRAINT "orders_remaining_amount_check" CHECK ((remaining_amount >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_shipping_address_check" CHECK ((char_length(shipping_address) <= 300));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_shipping_fee_check" CHECK ((shipping_fee >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_total_amount_check" CHECK ((total_amount >= 0));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_tracking_number_check" CHECK ((char_length(tracking_number) <= 60));

ALTER TABLE public."orders" ADD CONSTRAINT "orders_trust_amount_check" CHECK ((trust_amount >= 0));

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_discount_check" CHECK ((discount >= 0));

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_item_name_check" CHECK (((char_length(btrim(item_name)) >= 1) AND (char_length(btrim(item_name)) <= 150)));

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_pkey" PRIMARY KEY (id);

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_quantity_check" CHECK ((quantity > (0)::numeric));

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_subtotal_check" CHECK ((subtotal >= 0));

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_unit_price_check" CHECK ((unit_price >= 0));

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_amount_check" CHECK ((amount > 0));

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_description_check" CHECK ((char_length(description) <= 200));

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_notes_check" CHECK ((char_length(notes) <= 500));

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_payment_method_check" CHECK ((char_length(payment_method) <= 40));

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_pkey" PRIMARY KEY (id);

ALTER TABLE public."profiles" ADD CONSTRAINT "profiles_id_fkey" FOREIGN KEY (id) REFERENCES neon_auth."user"(id) ON DELETE CASCADE;

ALTER TABLE public."orders" ADD CONSTRAINT "orders_service_category_id_fkey" FOREIGN KEY (service_category_id) REFERENCES service_categories(id) ON DELETE RESTRICT;

ALTER TABLE public."order_items" ADD CONSTRAINT "order_items_order_id_fkey" FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE;

ALTER TABLE public."expenses" ADD CONSTRAINT "expenses_category_id_fkey" FOREIGN KEY (category_id) REFERENCES expense_categories(id) ON DELETE RESTRICT;

CREATE UNIQUE INDEX profiles_single_owner ON public.profiles USING btree (is_owner) WHERE is_owner;

CREATE UNIQUE INDEX service_categories_name_key ON public.service_categories USING btree (lower(btrim(name)));

CREATE UNIQUE INDEX expense_categories_name_key ON public.expense_categories USING btree (lower(btrim(name)));

CREATE INDEX orders_transaction_date_idx ON public.orders USING btree (transaction_date DESC, created_at DESC);

CREATE INDEX orders_order_status_idx ON public.orders USING btree (order_status);

CREATE INDEX orders_payment_status_idx ON public.orders USING btree (payment_status);

CREATE INDEX orders_service_category_idx ON public.orders USING btree (service_category_id);

CREATE INDEX orders_customer_phone_idx ON public.orders USING btree (customer_phone);

CREATE INDEX orders_customer_name_trgm ON public.orders USING gin (customer_name gin_trgm_ops);

CREATE INDEX orders_invoice_trgm ON public.orders USING gin (invoice_number gin_trgm_ops);

CREATE INDEX order_items_order_idx ON public.order_items USING btree (order_id, sort_order);

CREATE INDEX expenses_date_idx ON public.expenses USING btree (expense_date DESC, created_at DESC);

CREATE INDEX expenses_category_idx ON public.expenses USING btree (category_id);

CREATE OR REPLACE FUNCTION public.is_owner()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1 from public.profiles p
    where p.id = auth.uid() and p.is_owner
  );
$function$


CREATE OR REPLACE FUNCTION public.set_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  new.updated_at := now();
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION public.orders_compute()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
begin
  if tg_op = 'UPDATE' then
    -- Nomor nota & kunci idempoten tidak boleh diubah.
    new.invoice_number    := old.invoice_number;
    new.client_request_id := old.client_request_id;
    new.created_at        := old.created_at;
  end if;

  -- goods_total SELALU diturunkan dari order_items, kecuali saat save_order
  -- menulis item secara massal (nilainya sudah dihitung dari item yang sama).
  if coalesce(current_setting('hb.bulk_items', true), '') <> 'on' then
    if tg_op = 'INSERT' then
      new.goods_total := 0;
    else
      select coalesce(sum(subtotal), 0)::integer into new.goods_total
      from public.order_items where order_id = new.id;
    end if;
  end if;

  new.customer_name   := btrim(coalesce(new.customer_name, ''));
  new.customer_phone  := regexp_replace(coalesce(new.customer_phone, ''), '[^0-9+]', '', 'g');
  new.shipping_fee     := coalesce(new.shipping_fee, 0);
  new.additional_fee  := coalesce(new.additional_fee, 0);
  new.discount        := coalesce(new.discount, 0);
  new.paid_amount     := coalesce(new.paid_amount, 0);

  new.total_amount := new.goods_total + new.shipping_fee + new.additional_fee - new.discount;
  if new.total_amount < 0 then
    raise exception 'Diskon (Rp%) melebihi total tagihan.', new.discount
      using errcode = '22023';
  end if;

  new.sales_revenue := new.goods_total
                       + case when new.additional_fee_is_revenue then new.additional_fee else 0 end
                       - new.discount;
  new.trust_amount  := new.shipping_fee
                       + case when new.additional_fee_is_revenue then 0 else new.additional_fee end;
  new.tracking_number  := btrim(coalesce(new.tracking_number, ''));

  if new.payment_status = 'Lunas' then
    new.paid_amount := new.total_amount;
  elsif new.payment_status = 'Belum Bayar' then
    new.paid_amount := 0;
  elsif new.payment_status = 'DP' then
    if new.paid_amount <= 0 then
      raise exception 'Nominal DP harus lebih dari Rp0.' using errcode = '22023';
    end if;
    if new.paid_amount >= new.total_amount then
      raise exception 'Nominal DP (Rp%) harus lebih kecil dari total tagihan (Rp%). Pilih status Lunas jika sudah dibayar penuh.',
        new.paid_amount, new.total_amount using errcode = '22023';
    end if;
  end if;

  new.remaining_amount := new.total_amount - new.paid_amount;
  new.updated_at := now();
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION public.order_items_compute()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
declare
  v_gross integer;
begin
  new.item_name := btrim(new.item_name);
  new.discount  := coalesce(new.discount, 0);
  v_gross       := round(new.quantity * new.unit_price)::integer;
  if new.discount > v_gross then
    raise exception 'Diskon barang "%" (Rp%) melebihi harganya (Rp%).', new.item_name, new.discount, v_gross
      using errcode = '22023';
  end if;
  new.subtotal  := v_gross - new.discount;
  return new;
end;
$function$


CREATE OR REPLACE FUNCTION public.order_items_sync_parent()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
declare
  v_order_id uuid := coalesce(new.order_id, old.order_id);
begin
  if coalesce(current_setting('hb.bulk_items', true), '') = 'on' then
    return null;
  end if;
  update public.orders set updated_at = now() where id = v_order_id;
  if tg_op = 'UPDATE' and new.order_id is distinct from old.order_id then
    update public.orders set updated_at = now() where id = old.order_id;
  end if;
  return null;
end;
$function$


CREATE OR REPLACE FUNCTION public.next_invoice_number(p_date date)
 RETURNS text
 LANGUAGE plpgsql
AS $function$
declare
  v_cfg     jsonb;
  v_prefix  text;
  v_digits  integer;
  v_period  text := to_char(p_date, 'YYMM');
  v_n       integer;
  v_number  text;
begin
  if not public.is_owner() then
    raise exception 'Akses ditolak.' using errcode = '42501';
  end if;
  select setting_value into v_cfg from public.app_settings where setting_key = 'invoice';
  v_prefix := upper(regexp_replace(coalesce(v_cfg ->> 'prefix', 'HB'), '[^A-Za-z0-9]', '', 'g'));
  if v_prefix = '' then v_prefix := 'HB'; end if;
  v_digits := least(greatest(coalesce((v_cfg ->> 'digits')::integer, 3), 2), 6);

  loop
    -- INSERT ... ON CONFLICT DO UPDATE mengunci baris penghitung, sehingga dua
    -- penyimpanan bersamaan tidak akan pernah mendapat nomor yang sama.
    insert into public.invoice_counters as c (prefix, period, last_number)
    values (v_prefix, v_period, 1)
    on conflict (prefix, period)
      do update set last_number = c.last_number + 1, updated_at = now()
    returning c.last_number into v_n;

    v_number := v_prefix || '-' || v_period
             || lpad(v_n::text, greatest(v_digits, char_length(v_n::text)), '0');
    -- Pengaman ekstra bila ada nomor yang pernah dibuat manual.
    exit when not exists (select 1 from public.orders where invoice_number = v_number);
  end loop;
  return v_number;
end;
$function$


CREATE OR REPLACE FUNCTION public.get_order(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select to_jsonb(o)
    || jsonb_build_object(
         'service_name', sc.name,
         'items', coalesce((
            select jsonb_agg(to_jsonb(i) order by i.sort_order, i.created_at)
            from public.order_items i where i.order_id = o.id
         ), '[]'::jsonb))
  from public.orders o
  left join public.service_categories sc on sc.id = o.service_category_id
  where o.id = p_id;
$function$


CREATE OR REPLACE FUNCTION public.save_order(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
AS $function$
declare
  v_id        uuid := nullif(p ->> 'id', '')::uuid;
  v_req       uuid := nullif(p ->> 'client_request_id', '')::uuid;
  v_items     jsonb := coalesce(p -> 'items', '[]'::jsonb);
  v_date      date := coalesce(nullif(p ->> 'transaction_date', '')::date,
                               (now() at time zone 'Asia/Jakarta')::date);
  v_goods     integer := 0;
  v_existing  uuid;
  v_item      jsonb;
  v_qty       numeric;
  v_price     integer;
  v_disc      integer;
  v_gross     integer;
begin
  if not public.is_owner() then
    raise exception 'Akses ditolak.' using errcode = '42501';
  end if;
  if jsonb_typeof(v_items) <> 'array' then
    raise exception 'Format rincian barang tidak valid.' using errcode = '22023';
  end if;
  if jsonb_array_length(v_items) > 100 then
    raise exception 'Maksimal 100 item per nota.' using errcode = '22023';
  end if;

  -- Idempoten: permintaan yang sama sudah pernah tersimpan.
  if v_id is null and v_req is not null then
    select id into v_existing from public.orders where client_request_id = v_req;
    if found then
      return public.get_order(v_existing) || jsonb_build_object('_duplicate', true);
    end if;
  end if;

  -- Validasi & hitung total barang dari item.
  for v_item in select * from jsonb_array_elements(v_items) loop
    if char_length(btrim(coalesce(v_item ->> 'item_name', ''))) = 0 then
      raise exception 'Nama barang tidak boleh kosong.' using errcode = '22023';
    end if;
    v_qty   := coalesce(nullif(v_item ->> 'quantity', '')::numeric, 1);
    v_price := coalesce(nullif(v_item ->> 'unit_price', '')::integer, 0);
    if v_qty <= 0 then
      raise exception 'Jumlah barang "%" harus lebih dari 0.', v_item ->> 'item_name' using errcode = '22023';
    end if;
    if v_price < 0 then
      raise exception 'Harga barang "%" tidak boleh negatif.', v_item ->> 'item_name' using errcode = '22023';
    end if;
    v_disc  := coalesce(nullif(v_item ->> 'discount', '')::integer, 0);
    v_gross := round(round(v_qty, 2) * v_price)::integer;
    if v_disc < 0 then
      raise exception 'Diskon barang "%" tidak boleh negatif.', v_item ->> 'item_name' using errcode = '22023';
    end if;
    if v_disc > v_gross then
      raise exception 'Diskon barang "%" (Rp%) melebihi harganya (Rp%).', btrim(v_item ->> 'item_name'), v_disc, v_gross
        using errcode = '22023';
    end if;
    v_goods := v_goods + v_gross - v_disc;
  end loop;

  if nullif(p ->> 'service_category_id', '') is not null and not exists (
    select 1 from public.service_categories where id = (p ->> 'service_category_id')::uuid
  ) then
    raise exception 'Kategori penjualan tidak ditemukan.' using errcode = '22023';
  end if;

  perform set_config('hb.bulk_items', 'on', true);

  if v_id is null then
    begin
      insert into public.orders (
        invoice_number, client_request_id, transaction_date, customer_name, customer_phone,
        service_category_id, description, shipping_address, courier, tracking_number,
        goods_total, shipping_fee, additional_fee, additional_fee_is_revenue, discount,
        paid_amount, payment_method, payment_status, order_status, notes
      ) values (
        public.next_invoice_number(v_date), v_req, v_date,
        coalesce(p ->> 'customer_name', ''), coalesce(p ->> 'customer_phone', ''),
        nullif(p ->> 'service_category_id', '')::uuid,
        coalesce(p ->> 'description', ''), coalesce(p ->> 'shipping_address', ''),
        coalesce(p ->> 'courier', ''), coalesce(p ->> 'tracking_number', ''),
        v_goods,
        coalesce(nullif(p ->> 'shipping_fee', '')::integer, 0),
        coalesce(nullif(p ->> 'additional_fee', '')::integer, 0),
        coalesce((p ->> 'additional_fee_is_revenue')::boolean, true),
        coalesce(nullif(p ->> 'discount', '')::integer, 0),
        coalesce(nullif(p ->> 'paid_amount', '')::integer, 0),
        coalesce(nullif(p ->> 'payment_method', ''), 'Tunai'),
        coalesce(nullif(p ->> 'payment_status', ''), 'Belum Bayar'),
        coalesce(nullif(p ->> 'order_status', ''), 'Pesanan'),
        coalesce(p ->> 'notes', '')
      ) returning id into v_id;
    exception when unique_violation then
      -- Dua permintaan identik datang bersamaan: kembalikan yang sudah ada.
      select id into v_existing from public.orders where client_request_id = v_req;
      if v_existing is null then raise; end if;
      perform set_config('hb.bulk_items', 'off', true);
      return public.get_order(v_existing) || jsonb_build_object('_duplicate', true);
    end;
  else
    update public.orders set
      transaction_date          = v_date,
      customer_name             = coalesce(p ->> 'customer_name', ''),
      customer_phone            = coalesce(p ->> 'customer_phone', ''),
      service_category_id       = nullif(p ->> 'service_category_id', '')::uuid,
      description               = coalesce(p ->> 'description', ''),
      shipping_address          = coalesce(p ->> 'shipping_address', ''),
      courier                   = coalesce(p ->> 'courier', ''),
      tracking_number           = coalesce(p ->> 'tracking_number', ''),
      goods_total               = v_goods,
      shipping_fee               = coalesce(nullif(p ->> 'shipping_fee', '')::integer, 0),
      additional_fee            = coalesce(nullif(p ->> 'additional_fee', '')::integer, 0),
      additional_fee_is_revenue = coalesce((p ->> 'additional_fee_is_revenue')::boolean, true),
      discount                  = coalesce(nullif(p ->> 'discount', '')::integer, 0),
      paid_amount               = coalesce(nullif(p ->> 'paid_amount', '')::integer, 0),
      payment_method            = coalesce(nullif(p ->> 'payment_method', ''), 'Tunai'),
      payment_status            = coalesce(nullif(p ->> 'payment_status', ''), 'Belum Bayar'),
      order_status              = coalesce(nullif(p ->> 'order_status', ''), 'Pesanan'),
      notes                     = coalesce(p ->> 'notes', '')
    where id = v_id;
    if not found then
      raise exception 'Transaksi tidak ditemukan.' using errcode = 'P0002';
    end if;
    delete from public.order_items where order_id = v_id;
  end if;

  insert into public.order_items (order_id, item_name, quantity, unit_price, discount, sort_order)
  select v_id,
         btrim(e.value ->> 'item_name'),
         round(coalesce(nullif(e.value ->> 'quantity', '')::numeric, 1), 2),
         coalesce(nullif(e.value ->> 'unit_price', '')::integer, 0),
         coalesce(nullif(e.value ->> 'discount', '')::integer, 0),
         e.ordinality::integer
  from jsonb_array_elements(v_items) with ordinality as e(value, ordinality);

  -- Hitung ulang dari item yang benar-benar tersimpan (verifikasi akhir).
  perform set_config('hb.bulk_items', 'off', true);
  update public.orders set updated_at = now() where id = v_id;

  return public.get_order(v_id);
end;
$function$


CREATE OR REPLACE FUNCTION public.get_financial_summary(p_start date, p_end date)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  with o as (
    select * from public.orders
    where transaction_date between p_start and p_end
  ),
  e as (
    select * from public.expenses
    where expense_date between p_start and p_end
  ),
  agg as (
    select
      count(*) filter (where order_status <> 'Dibatalkan')                                   as order_count,
      count(*) filter (where order_status = 'Selesai')                                       as completed_count,
      count(*) filter (where order_status not in ('Selesai', 'Dibatalkan'))                  as open_count,
      count(*) filter (where order_status = 'Dibatalkan')                                    as cancelled_count,
      count(*) filter (where order_status <> 'Dibatalkan' and payment_status <> 'Lunas')     as unpaid_count,
      coalesce(sum(total_amount)     filter (where order_status <> 'Dibatalkan'), 0)         as total_value,
      coalesce(sum(paid_amount)      filter (where order_status <> 'Dibatalkan'), 0)         as cash_in,
      coalesce(sum(remaining_amount) filter (where order_status <> 'Dibatalkan'), 0)         as receivables,
      coalesce(sum(trust_amount)     filter (where order_status <> 'Dibatalkan'), 0)         as trust_funds,
      coalesce(sum(sales_revenue)  filter (where order_status = 'Selesai'), 0)             as sales_revenue,
      coalesce(sum(sales_revenue)  filter (where order_status not in ('Selesai', 'Dibatalkan')), 0) as pending_revenue
    from o
  ),
  ex as (
    select count(*) as expense_count, coalesce(sum(amount), 0) as expense_total from e
  ),
  bycat as (
    select coalesce(jsonb_agg(jsonb_build_object('category', c.name, 'total', t.total, 'count', t.cnt)
                              order by t.total desc), '[]'::jsonb) as list
    from (select category_id, sum(amount) as total, count(*) as cnt from e group by category_id) t
    join public.expense_categories c on c.id = t.category_id
  ),
  bysvc as (
    select coalesce(jsonb_agg(jsonb_build_object('service', coalesce(s.name, 'Tanpa kategori'),
                                                 'count', t.cnt, 'revenue', t.revenue)
                              order by t.revenue desc), '[]'::jsonb) as list
    from (select service_category_id, count(*) as cnt,
                 coalesce(sum(sales_revenue) filter (where order_status = 'Selesai'), 0) as revenue
          from o where order_status <> 'Dibatalkan' group by service_category_id) t
    left join public.service_categories s on s.id = t.service_category_id
  )
  select jsonb_build_object(
    'start', p_start,
    'end', p_end,
    'order_count', agg.order_count,
    'completed_count', agg.completed_count,
    'open_count', agg.open_count,
    'cancelled_count', agg.cancelled_count,
    'unpaid_count', agg.unpaid_count,
    'total_value', agg.total_value,
    'cash_in', agg.cash_in,
    'receivables', agg.receivables,
    'trust_funds', agg.trust_funds,
    'sales_revenue', agg.sales_revenue,
    'pending_revenue', agg.pending_revenue,
    'expense_count', ex.expense_count,
    'expense_total', ex.expense_total,
    'net_profit', agg.sales_revenue - ex.expense_total,
    'expenses_by_category', bycat.list,
    'by_service', bysvc.list
  )
  from agg, ex, bycat, bysvc;
$function$


CREATE OR REPLACE FUNCTION public.get_daily_series(p_start date, p_end date)
 RETURNS TABLE(day date, order_count integer, cash_in bigint, sales_revenue bigint, expense_total bigint, net_profit bigint)
 LANGUAGE sql
 STABLE
AS $function$
  with days as (
    select d::date as day
    from generate_series(p_start, least(p_end, p_start + 399), interval '1 day') d
  ),
  o as (
    select transaction_date as day,
           count(*) filter (where order_status <> 'Dibatalkan')::integer as order_count,
           coalesce(sum(paid_amount) filter (where order_status <> 'Dibatalkan'), 0) as cash_in,
           coalesce(sum(sales_revenue) filter (where order_status = 'Selesai'), 0) as sales_revenue
    from public.orders
    where transaction_date between p_start and p_end
    group by transaction_date
  ),
  e as (
    select expense_date as day, sum(amount) as expense_total
    from public.expenses
    where expense_date between p_start and p_end
    group by expense_date
  )
  select d.day,
         coalesce(o.order_count, 0),
         coalesce(o.cash_in, 0)::bigint,
         coalesce(o.sales_revenue, 0)::bigint,
         coalesce(e.expense_total, 0)::bigint,
         (coalesce(o.sales_revenue, 0) - coalesce(e.expense_total, 0))::bigint
  from days d
  left join o on o.day = d.day
  left join e on e.day = d.day
  order by d.day;
$function$


CREATE OR REPLACE FUNCTION public.get_outstanding()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  select jsonb_build_object(
    'open_count',   count(*) filter (where order_status not in ('Selesai', 'Dibatalkan')),
    'unpaid_count', count(*) filter (where order_status <> 'Dibatalkan' and payment_status <> 'Lunas'),
    'receivables',  coalesce(sum(remaining_amount) filter (where order_status <> 'Dibatalkan'), 0)
  )
  from public.orders;
$function$


CREATE OR REPLACE FUNCTION public.get_balance(p_as_of date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
AS $function$
  with cfg as (
    select coalesce((s.setting_value ->> 'opening_amount')::bigint, 0) as opening,
           nullif(s.setting_value ->> 'start_date', '')::date as start_date
    from (select 1) one
    left join public.app_settings s on s.setting_key = 'balance'
  ),
  d as (
    select coalesce(p_as_of, (now() at time zone 'Asia/Jakarta')::date) as as_of
  ),
  r as (
    select coalesce(sum(o.sales_revenue), 0) as revenue
    from public.orders o, cfg, d
    where o.order_status = 'Selesai'
      and o.transaction_date <= d.as_of
      and (cfg.start_date is null or o.transaction_date >= cfg.start_date)
  ),
  e as (
    select coalesce(sum(x.amount), 0) as expenses
    from public.expenses x, cfg, d
    where x.expense_date <= d.as_of
      and (cfg.start_date is null or x.expense_date >= cfg.start_date)
  )
  select jsonb_build_object(
    'as_of', d.as_of,
    'opening_amount', cfg.opening,
    'start_date', cfg.start_date,
    'sales_revenue', r.revenue,
    'expense_total', e.expenses,
    'balance', cfg.opening + r.revenue - e.expenses
  )
  from cfg, d, r, e;
$function$


ALTER TABLE public."profiles" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."service_categories" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."expense_categories" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."app_settings" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."invoice_counters" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."orders" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."order_items" ENABLE ROW LEVEL SECURITY;

ALTER TABLE public."expenses" ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_self_select" ON public."profiles" AS PERMISSIVE FOR SELECT TO "authenticated" USING ((id = auth.uid())) ;

CREATE POLICY "profiles_self_update" ON public."profiles" AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((id = auth.uid())) WITH CHECK ((id = auth.uid()));

CREATE POLICY "owner_all" ON public."service_categories" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."expense_categories" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."app_settings" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."invoice_counters" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."orders" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."order_items" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

CREATE POLICY "owner_all" ON public."expenses" AS PERMISSIVE FOR ALL TO "authenticated" USING (is_owner()) WITH CHECK (is_owner());

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM anonymous,authenticated;

REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA public FROM PUBLIC,anonymous,authenticated;
