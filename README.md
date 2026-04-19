# Sistema de Notas - Full Stack

Sistema de gestión de notas estudiantiles con autenticación, persistencia en base de datos, importación desde Excel/CSV y panel de administración para profesores.

## 🚀 Tecnologías

- **Frontend**: React 18 + Vite + React Router
- **Backend**: Node.js + Express
- **Base de datos**: PostgreSQL (Supabase)
- **Hosting**: Render (Web Service + Static Site)

## 📋 Requisitos Previos

1. Cuenta en [GitHub](https://github.com)
2. Cuenta en [Supabase](https://supabase.com) (gratuita)
3. Cuenta en [Render](https://render.com) (gratuita)

## 🗄️ Configuración de Supabase (Base de Datos)

### Paso 1: Crear proyecto
1. Ve a [supabase.com](https://supabase.com) e inicia sesión
2. Click en "New Project"
3. Nombre: `sistema-notas`
4. Contraseña segura (guárdala bien)
5. Región: selecciona la más cercana a tu ubicación
6. Espera a que se cree (1-2 minutos)

### Paso 2: Crear tablas
Ve al SQL Editor y ejecuta:

```sql
-- Tabla de usuarios (profesores y estudiantes)
create table users (
  id uuid default gen_random_uuid() primary key,
  carnet text unique not null,
  name text not null,
  password text not null,
  role text not null check (role in ('profesor', 'estudiante')),
  group text,
  semestre text,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- Tabla de estudiantes con notas
create table students (
  id uuid default gen_random_uuid() primary key,
  carnet text unique not null,
  name text not null,
  group text,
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

-- Políticas de seguridad (RLS)
alter table users enable row level security;
alter table students enable row level security;

create policy "Allow all" on users for all using (true) with check (true);
create policy "Allow all" on students for all using (true) with check (true);
```

### Paso 3: Crear usuario profesor demo
```sql
-- Insertar profesor (contraseña: admin123)
insert into users (carnet, name, password, role)
values (
  'admin',
  'Profesor Administrador',
  '$2a$10$YourHashedPasswordHere',
  'profesor'
);
```

**Nota**: La contraseña está hasheada. Para generar el hash, usa la herramienta online [bcrypt-generator.com](https://bcrypt-generator.com) con "admin123" y rounds 10.

### Paso 4: Obtener credenciales
1. Ve a Project Settings > API
2. Copia:
   - **URL**: `https://tu-proyecto.supabase.co`
   - **anon public** (service_role key para el servidor)

## 📦 Subir a GitHub

### Paso 1: Crear repositorio
1. Ve a github.com y crea nuevo repositorio
2. Nombre: `sistema-notas`
3. No inicialices con README (ya lo tenemos)

### Paso 2: Subir archivos
```bash
# En tu computadora, navega a la carpeta del proyecto
cd sistema-notas

# Inicializar git
git init

# Agregar todos los archivos
git add .

# Commit inicial
git commit -m "Initial commit: Sistema de Notas v1.0"

# Conectar con GitHub (reemplaza TU_USUARIO)
git remote add origin https://github.com/TU_USUARIO/sistema-notas.git

# Subir
git push -u origin main
```

## 🚀 Deploy en Render

### Paso 1: Crear Web Service (Backend)
1. En Render, click "New +" > "Web Service"
2. Conecta tu repositorio de GitHub
3. Configuración:
   - **Name**: `sistema-notas-api`
   - **Root Directory**: `server`
   - **Runtime**: Node
   - **Build Command**: `npm install`
   - **Start Command**: `npm start`
4. En "Environment Variables", agrega:
   - `SUPABASE_URL`: tu URL de Supabase
   - `SUPABASE_KEY`: tu service_role key
   - `JWT_SECRET`: genera una clave segura (mínimo 32 caracteres)
5. Click "Create Web Service"

### Paso 2: Crear Static Site (Frontend)
1. En Render, click "New +" > "Static Site"
2. Conecta tu repositorio
3. Configuración:
   - **Name**: `sistema-notas-web`
   - **Root Directory**: `client`
   - **Build Command**: `npm install && npm run build`
   - **Publish Directory**: `dist`
4. En "Environment Variables", agrega:
   - `VITE_API_URL`: URL de tu Web Service (ej: `https://sistema-notas-api.onrender.com`)
5. Click "Create Static Site"

### Paso 3: Actualizar CORS (Importante)
Una vez que tengas la URL del frontend, actualiza el backend:

En `server/index.js`, modifica la línea de CORS:
```javascript
app.use(cors({
  origin: ['https://sistema-notas-web.onrender.com', 'http://localhost:3000']
}));
```

Haz commit y push para actualizar.

## 🔧 Desarrollo Local

### Backend
```bash
cd server
cp .env.example .env
# Edita .env con tus credenciales de Supabase
npm install
npm run dev
```

### Frontend
```bash
cd client
npm install
npm run dev
```

La app estará en `http://localhost:3000` y la API en `http://localhost:10000`.

## 📱 Uso

### Profesor
- Login con carnet `admin` y contraseña `admin123`
- Importar estudiantes desde Excel/CSV
- Editar notas en línea
- Exportar datos a CSV
- Ver estadísticas del grupo

### Estudiante
- Login con su carnet y contraseña
- Ver sus notas individuales
- Ver resumen de desempeño

## 📊 Estructura del Excel de Importación

El archivo debe tener estas columnas:
- Carnet
- Nombre
- Grupo
- Semestre
- Tarea1, Tarea2, I Parcial, Tarea 3, Quiz 1, Corte 1, Corte 2, II Parcial

## 🔒 Seguridad

- Contraseñas hasheadas con bcrypt
- Autenticación JWT
- CORS configurado
- RLS habilitado en Supabase

## 💰 Costos

Todo el stack es **GRATUITO**:
- Render: 750 horas/mes de runtime
- Supabase: 500MB base de datos + 2GB almacenamiento
- GitHub: Repositorios ilimitados

## 🆘 Solución de Problemas

### Error CORS
Verifica que la URL del frontend esté en la configuración CORS del backend.

### Error de conexión a Supabase
Verifica que las credenciales sean correctas y que el proyecto esté activo.

### Datos no se guardan
Verifica que las políticas RLS estén configuradas correctamente.

## 📄 Licencia

MIT - Libre para uso educativo.
