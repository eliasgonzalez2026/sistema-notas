-- Script de inicialización completo para Supabase
-- Ejecutar esto en el SQL Editor de Supabase

-- 1. Crear tabla de usuarios
create table if not exists users (
  id uuid default gen_random_uuid() primary key,
  carnet text unique not null,
  name text not null,
  password text not null,
  role text not null check (role in ('profesor', 'estudiante')),
  "group" text,
  semestre text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Crear tabla de estudiantes con notas
create table if not exists students (
  id uuid default gen_random_uuid() primary key,
  carnet text unique not null,
  name text not null,
  "group" text,
  semestre text,
  tarea1 numeric default 0,
  tarea2 numeric default 0,
  i_parcial numeric default 0,
  tarea3 numeric default 0,
  quiz1 numeric default 0,
  corte1 numeric default 0,
  corte2 numeric default 0,
  ii_parcial numeric default 0,
  total numeric default 0,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null,
  updated_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 3. Habilitar Row Level Security
alter table users enable row level security;
alter table students enable row level security;

-- 4. Crear políticas de acceso
-- Nota: En producción, deberías usar políticas más restrictivas
create policy "Allow all operations on users" 
  on users for all 
  using (true) 
  with check (true);

create policy "Allow all operations on students" 
  on students for all 
  using (true) 
  with check (true);

-- 5. Crear función para actualizar timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = timezone('utc'::text, now());
  return new;
end;
$$ language plpgsql;

-- 6. Crear trigger para actualizar timestamp
create trigger update_students_updated_at
  before update on students
  for each row
  execute function update_updated_at_column();

-- 7. Insertar usuario profesor demo
-- Contraseña: admin123 (hasheada con bcrypt, 10 rounds)
insert into users (carnet, name, password, role)
values (
  'admin',
  'Profesor Administrador',
  '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
  'profesor'
)
on conflict (carnet) do nothing;

-- 8. Crear índices para mejorar rendimiento
create index if not exists idx_students_group on students("group");
create index if not exists idx_students_carnet on students(carnet);
create index if not exists idx_users_carnet on users(carnet);

-- Verificación
select 'Tablas creadas correctamente' as status;
