-- Run once in Supabase Dashboard > SQL Editor.

create table if not exists public.storyline_projects (
  id text not null,
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null default 'Untitled Story',
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);

alter table public.storyline_projects enable row level security;

create policy "Users can read their own Storyline projects"
on public.storyline_projects for select
using (auth.uid() = user_id);

create policy "Users can create their own Storyline projects"
on public.storyline_projects for insert
with check (auth.uid() = user_id);

create policy "Users can update their own Storyline projects"
on public.storyline_projects for update
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

create policy "Users can delete their own Storyline projects"
on public.storyline_projects for delete
using (auth.uid() = user_id);

-- Private image bucket. Object paths are <auth.uid>/<image-id>.
insert into storage.buckets (id, name, public)
values ('storyline-images', 'storyline-images', false)
on conflict (id) do update set public = false;

create policy "Users can read their own Storyline images"
on storage.objects for select
to authenticated
using (
  bucket_id = 'storyline-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Users can upload their own Storyline images"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'storyline-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Users can update their own Storyline images"
on storage.objects for update
to authenticated
using (
  bucket_id = 'storyline-images'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'storyline-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);

create policy "Users can delete their own Storyline images"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'storyline-images'
  and (storage.foldername(name))[1] = auth.uid()::text
);
