-- Public LabLinks workspace. Run once in Supabase SQL Editor.
create table if not exists public.labs (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  word_url text,
  excel_url text,
  created_at timestamptz not null default now()
);
create table if not exists public.lab_files (
  id uuid primary key default gen_random_uuid(),
  lab_id uuid not null references public.labs(id) on delete cascade,
  doc_type text not null check (doc_type in ('word','excel')),
  filename text not null,
  storage_path text not null unique,
  uploader_name text not null,
  created_at timestamptz not null default now()
);
alter table public.labs enable row level security;
alter table public.lab_files enable row level security;
revoke all on table public.labs, public.lab_files from anon, authenticated;
grant select, insert, update, delete on public.labs to anon, authenticated;
grant select, insert, delete on public.lab_files to anon, authenticated;
create policy "open lab list" on public.labs for all to anon, authenticated using (true) with check (true);
create policy "open file history" on public.lab_files for all to anon, authenticated using (true) with check (true);
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('lab-files','lab-files',false,52428800,array['application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/rtf','application/vnd.oasis.opendocument.text','application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','application/vnd.ms-excel.sheet.macroEnabled.12','text/csv','application/vnd.oasis.opendocument.spreadsheet','application/octet-stream'])
on conflict (id) do update set public=false,file_size_limit=52428800;
create policy "open file downloads" on storage.objects for select to anon, authenticated using (bucket_id='lab-files');
create policy "open file uploads" on storage.objects for insert to anon, authenticated with check (bucket_id='lab-files');
create policy "open file deletes" on storage.objects for delete to anon, authenticated using (bucket_id='lab-files');
