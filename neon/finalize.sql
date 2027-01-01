-- Run after data copy and owner ID mapping.\nCREATE TRIGGER profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER expenses_updated_at BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER app_settings_updated_at BEFORE UPDATE ON public.app_settings FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER order_items_compute BEFORE INSERT OR UPDATE ON public.order_items FOR EACH ROW EXECUTE FUNCTION order_items_compute();

CREATE TRIGGER order_items_sync_parent AFTER INSERT OR DELETE OR UPDATE ON public.order_items FOR EACH ROW EXECUTE FUNCTION order_items_sync_parent();

CREATE TRIGGER orders_compute BEFORE INSERT OR UPDATE ON public.orders FOR EACH ROW EXECUTE FUNCTION orders_compute();

GRANT USAGE ON SCHEMA public TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.service_categories,public.expense_categories,public.app_settings,public.invoice_counters,public.orders,public.order_items,public.expenses TO authenticated;

GRANT SELECT ON public.profiles TO authenticated;

GRANT UPDATE (full_name) ON public.profiles TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_owner(),public.next_invoice_number(date),public.get_order(uuid),public.save_order(jsonb),public.get_financial_summary(date,date),public.get_daily_series(date,date),public.get_outstanding(),public.get_balance(date) TO authenticated;
