do $$
begin
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'activations'
      and column_name = 'device_fingerprint'
  ) then
    alter table public.activations rename column device_fingerprint to hardware_id;
  end if;
end
$$;
