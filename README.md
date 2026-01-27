# Scraping Web Tool

Herramienta de web scraping y gestión de campañas de email construida con Ruby on Rails 8.0.

## Descripción

Esta aplicación permite:

- **Gestión de Listas**: Crear y organizar listas de URLs para hacer scraping
- **Web Scraping**: Extraer automáticamente información de sitios web (título, descripción, emails, teléfonos, redes sociales, dirección)
- **Importación de URLs**: Importar URLs desde archivos TXT
- **Exportación a Excel**: Generar archivos Excel con los datos extraídos
- **Campañas de Email**: Enviar emails a los contactos encontrados con integración opcional de OpenAI para mejorar el contenido

## Tecnologías

- **Ruby on Rails 8.0.4**
- **PostgreSQL** - Base de datos
- **Tailwind CSS** - Estilos
- **Hotwire (Turbo + Stimulus)** - Interactividad frontend
- **Sidekiq + Redis** - Procesamiento en background
- **Nokogiri** - Web scraping
- **WriteXLSX** - Exportación Excel
- **Docker** - Containerización

## Requisitos

- Ruby 3.3+
- PostgreSQL 14+
- Redis (para Sidekiq)
- Node.js (para assets)

## Instalación

```bash
# Clonar repositorio
git clone <repo-url>
cd scraping-web-tool

# Instalar dependencias
bundle install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales

# Crear y migrar base de datos
rails db:create db:migrate

# Iniciar servidor
bin/dev
```

## Ejecución con Docker

```bash
docker-compose up --build
```

## Estructura del Proyecto

```
app/
├── controllers/
│   ├── lists_controller.rb      # CRUD de listas + acciones de scraping
│   ├── registers_controller.rb   # CRUD de registros (URLs)
│   └── sent_emails_controller.rb # Gestión de emails enviados
├── models/
│   ├── list.rb                   # Lista de URLs
│   ├── register.rb               # URL individual con datos extraídos
│   └── sent_email.rb             # Registro de email enviado
├── services/
│   ├── web_scraper_service.rb    # Lógica de web scraping
│   ├── url_import_service.rb     # Importación de URLs desde TXT
│   ├── excel_export_service.rb   # Exportación a Excel
│   └── email_campaign_service.rb # Envío de emails
└── jobs/
    └── ...                       # Jobs para procesamiento async
```

## Flujo de Uso

1. **Crear una Lista**: Define un nombre y ubicación opcional
2. **Agregar URLs**: Manualmente o importando desde archivo TXT
3. **Ejecutar Scraping**: Extrae datos de todas las URLs de la lista
4. **Exportar a Excel**: Descarga los datos en formato .xlsx
5. **Enviar Emails**: Contacta a los emails encontrados

## API Endpoints

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | `/lists` | Listar todas las listas |
| POST | `/lists` | Crear nueva lista |
| GET | `/lists/:id` | Ver detalle de lista |
| POST | `/lists/:id/start_scraping` | Iniciar scraping |
| GET | `/lists/:id/generate_excel` | Descargar Excel |
| POST | `/lists/:id/import_txt` | Importar URLs desde TXT |
| POST | `/lists/:id/send_email` | Enviar email |

## Variables de Entorno

```bash
DATABASE_URL=postgres://user:pass@localhost/scraping_web_tool
REDIS_URL=redis://localhost:6379/0
OPENAI_API_KEY=sk-... # Opcional, para mejorar contenido de emails
```

## Tests

```bash
# Ejecutar tests
rails test

# Tests de sistema
rails test:system
```

## Licencia

MIT
