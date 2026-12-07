-- ONLYOFFICE で編集した書類 (0239): when the document server says an edited
-- document is ready, the office-callback function keeps the file (in the
-- same folder as the version it came from) and records it here as that
-- document's next version, by the person who edited it. Only that function
-- (service role) may.
create or replace function public.pc_doc_from_office(p_doc bigint, p_path text, p_file_name text, p_user uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  d public.pc_docs;
  v_version integer;
  v_id bigint;
begin
  select * into d from public.pc_docs where id = p_doc;
  if d.id is null then
    raise exception 'pc doc % not found', p_doc;
  end if;
  if split_part(coalesce(p_path, ''), '/', 1) <> split_part(d.storage_path, '/', 1) then
    raise exception 'pc_file_path';
  end if;
  select coalesce(max(version), 0) + 1 into v_version from public.pc_docs
   where kind = d.kind and case_id is not distinct from d.case_id and shipment_id is not distinct from d.shipment_id
     and (d.case_id is not null or d.shipment_id is not null or order_id is not distinct from d.order_id);
  insert into public.pc_docs (order_id, case_id, shipment_id, kind, version, title, file_name, storage_path, note, created_by)
  values (d.order_id, d.case_id, d.shipment_id, d.kind, v_version, d.title, coalesce(nullif(p_file_name, ''), d.file_name),
          p_path, 'ONLYOFFICE: v' || d.version || ' を編集', p_user)
  returning id into v_id;
  return jsonb_build_object('id', v_id, 'version', v_version);
end;
$$;
revoke execute on function public.pc_doc_from_office(bigint, text, text, uuid) from public, anon, authenticated;
grant execute on function public.pc_doc_from_office(bigint, text, text, uuid) to service_role;
