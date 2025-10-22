# Odoo 19.0 Docker Compose Setup

Production-ready Odoo 19.0 setup with Docker Compose, featuring PostgreSQL 16, Redis for session storage, Nginx load balancer, and support for multiple instances.

## Features

- **Odoo 19.0** (Community Edition) - Latest version with custom image
- **PostgreSQL 16** with persistent storage and UUID support
- **Redis 7** for session storage and caching
- **Nginx** as reverse proxy and load balancer
- **Multi-instance support** with horizontal scaling
- **Custom addons** support with automatic dependency installation
- **Python dependencies** (pandas, numpy) pre-installed
- **Environment-based configuration** (no hardcoded credentials)
- **Persistent volumes** for data safety
- **Health checks** for all services
- **Production-ready** performance settings

## Quick Start

### 1. Prerequisites

- Docker Engine 20.10+
- Docker Compose V2+

### 2. Configuration

1. Copy the environment template:
   ```bash
   cp .env.example .env
   ```

2. Edit `.env` and update the following **required** values:
   ```bash
   # Database credentials
   POSTGRES_PASSWORD=your_secure_postgres_password

   # Odoo admin password
   ODOO_ADMIN_PASSWD=your_secure_admin_password

   # SMTP configuration (for sending emails)
   SMTP_USER=your-email@gmail.com
   SMTP_PASSWORD=your_app_password
   SMTP_FROM=your-email@gmail.com
   ```

3. Update credentials in `config/odoo.conf`:
   - Match `db_password` with `POSTGRES_PASSWORD` from `.env`
   - Match `admin_passwd` with `ODOO_ADMIN_PASSWD` from `.env`
   - Update SMTP settings if using email features

### 3. Start Services

Start all services:
```bash
docker compose up -d
```

Check service status:
```bash
docker compose ps
```

View logs:
```bash
docker compose logs -f
```

View specific service logs:
```bash
docker compose logs -f odoo
docker compose logs -f nginx
```

### 4. Access Odoo

- **URL**: http://localhost:8069
- **Default Database**: Create a new database on first access
- **Master Password**: Use the value from `ODOO_ADMIN_PASSWD` in `.env`

## Multi-Instance Support

Scale Odoo to multiple instances for high availability and load balancing:

### Scale to 3 instances:
```bash
docker compose up -d --scale odoo=3
```

### Scale to 5 instances:
```bash
docker compose up -d --scale odoo=5
```

### Scale back to 1 instance:
```bash
docker compose up -d --scale odoo=1
```

### Check running instances:
```bash
docker compose ps odoo
```

**Note**:
- Redis is **required** for multi-instance support (already configured)
- Nginx automatically load balances across all instances
- Sessions are shared via Redis, so users won't lose their session when requests hit different instances

## Custom Addons

### Add your custom addons:

1. Place your addon directories in the `./addons/` folder:
   ```
   addons/
   ├── my_custom_module/
   │   ├── __init__.py
   │   ├── __manifest__.py
   │   └── ...
   └── another_module/
       ├── __init__.py
       ├── __manifest__.py
       └── ...
   ```

   **Important**: Ensure modules are directly in the `addons/` directory, not nested in subdirectories.

2. Restart Odoo:
   ```bash
   docker compose restart odoo
   ```

3. Update the app list in Odoo:
   - Go to **Apps** menu
   - Click **Update Apps List**
   - Search for your module
   - Click **Install**

### Adding Python Dependencies

If your custom addons require additional Python packages:

1. Add them to `requirements.txt`:
   ```
   # requirements.txt
   pandas>=2.0.0
   your-package>=1.0.0
   ```

2. Rebuild the custom Odoo image:
   ```bash
   docker compose build odoo
   ```

3. Restart services:
   ```bash
   docker compose up -d --force-recreate odoo
   ```

**Pre-installed packages**: pandas, numpy

## Database Management

### Access database manager:
- URL: http://localhost:8069/web/database/manager
- Master Password: Value from `ODOO_ADMIN_PASSWD` in `.env`

### Backup database:
```bash
docker compose exec db pg_dump -U odoo -d your_database_name > backup.sql
```

### Restore database:
```bash
docker compose exec -T db psql -U odoo -d your_database_name < backup.sql
```

### Connect to PostgreSQL:
```bash
docker compose exec db psql -U odoo -d postgres
```

## Service Ports

| Service    | Internal Port | External Port | Description                    |
|------------|---------------|---------------|--------------------------------|
| Nginx      | 80            | 8069          | Main entry point (load balancer) |
| Odoo       | 8069          | -             | Odoo HTTP (behind Nginx)       |
| Odoo       | 8072          | -             | Odoo WebSocket (behind Nginx)  |
| PostgreSQL | 5432          | -             | Database (internal only)       |
| Redis      | 6379          | -             | Cache/Sessions (internal only) |

## Environment Variables

### PostgreSQL Configuration
- `POSTGRES_DB`: Database name (default: `postgres`)
- `POSTGRES_USER`: Database user (default: `odoo`)
- `POSTGRES_PASSWORD`: Database password (**required**)
- `POSTGRES_HOST`: Database host (default: `db`)
- `POSTGRES_PORT`: Database port (default: `5432`)

### Odoo Configuration
- `ODOO_ADMIN_PASSWD`: Master password for database management (**required**)
- `ODOO_DB_FILTER`: Database filter regex (default: `.*`)
- `ODOO_WORKERS`: Number of worker processes (default: `4`)
- `ODOO_MAX_CRON_THREADS`: Number of cron threads (default: `2`)
- `ODOO_LIMIT_MEMORY_HARD`: Hard memory limit in bytes (default: `2684354560` = 2.5GB)
- `ODOO_LIMIT_MEMORY_SOFT`: Soft memory limit in bytes (default: `2147483648` = 2GB)

### Redis Configuration
- `REDIS_HOST`: Redis hostname (default: `redis`)
- `REDIS_PORT`: Redis port (default: `6379`)

### SMTP Configuration
- `SMTP_HOST`: SMTP server (e.g., `smtp.gmail.com`)
- `SMTP_PORT`: SMTP port (default: `587`)
- `SMTP_USER`: Email address for sending
- `SMTP_PASSWORD`: Email password or app password
- `SMTP_FROM`: From email address
- `SMTP_SSL`: Encryption method (`starttls` or `ssl`)

### Nginx Configuration
- `NGINX_PORT`: External port for Nginx (default: `8069`)

## Performance Tuning

### For production environments:

1. Adjust worker count based on CPU cores:
   ```bash
   # Formula: (CPU cores * 2) + 1
   ODOO_WORKERS=9  # For 4 CPU cores
   ```

2. Increase memory limits for large databases:
   ```bash
   ODOO_LIMIT_MEMORY_HARD=5368709120  # 5GB
   ODOO_LIMIT_MEMORY_SOFT=4294967296  # 4GB
   ```

3. Scale instances based on load:
   ```bash
   docker compose up -d --scale odoo=5
   ```

## Maintenance

### Stop services:
```bash
docker compose down
```

### Stop and remove volumes (⚠️ deletes all data):
```bash
docker compose down -v
```

### Restart a specific service:
```bash
docker compose restart odoo
docker compose restart nginx
```

### Update Odoo to latest 19.0 image:
```bash
docker compose pull odoo
docker compose up -d
```

### View resource usage:
```bash
docker stats
```

## Troubleshooting

### Odoo won't start:
1. Check logs: `docker compose logs odoo`
2. Verify database connection: `docker compose exec db psql -U odoo -d postgres -c '\l'`
3. Ensure passwords match in `.env` and `config/odoo.conf`

### Can't access Odoo:
1. Check if all services are running: `docker compose ps`
2. Check Nginx logs: `docker compose logs nginx`
3. Verify port 8069 is not in use: `lsof -i :8069` (macOS/Linux) or `netstat -ano | findstr :8069` (Windows)

### Database connection errors:
1. Wait for PostgreSQL to be ready: `docker compose logs db`
2. Check health: `docker compose exec db pg_isready -U odoo`

### Session issues with multiple instances:
1. Verify Redis is running: `docker compose ps redis`
2. Check Redis connection: `docker compose exec redis redis-cli ping`
3. Ensure `enable_redis = True` in `config/odoo.conf`

### Custom addon not appearing:
1. Verify addon structure (must have `__init__.py` and `__manifest__.py`)
2. Restart Odoo: `docker compose restart odoo`
3. Update app list in Odoo interface
4. Check logs for errors: `docker compose logs odoo | grep -i "your_addon_name"`

## File Structure

```
odoo19docker/
├── docker-compose.yml          # Docker Compose configuration
├── .env                        # Environment variables (gitignored)
├── .env.example                # Environment template
├── .gitignore                  # Git ignore rules
├── README.md                   # This file
├── config/
│   ├── odoo.conf              # Odoo configuration file
│   └── nginx.conf             # Nginx load balancer configuration
└── addons/                     # Custom Odoo addons directory
    └── .gitkeep               # Placeholder for Git
```

## Security Notes

- **Never commit `.env`** file to version control (already in `.gitignore`)
- Change default passwords in production
- Use strong, unique passwords for `POSTGRES_PASSWORD` and `ODOO_ADMIN_PASSWD`
- For Gmail SMTP, use [App Passwords](https://support.google.com/accounts/answer/185833)
- Consider using Docker secrets for sensitive data in production
- Restrict database manager access in production by setting `list_db = False` in `odoo.conf`

## Additional Resources

- [Odoo Official Documentation](https://www.odoo.com/documentation/19.0/)
- [Docker Official Image](https://hub.docker.com/_/odoo)
- [PostgreSQL Docker Image](https://hub.docker.com/_/postgres)
- [Redis Docker Image](https://hub.docker.com/_/redis)
- [Nginx Docker Image](https://hub.docker.com/_/nginx)

## License

This configuration is provided as-is. Odoo itself is licensed under LGPL v3.

## Support

For issues related to:
- **This setup**: Create an issue in your repository
- **Odoo**: Visit [Odoo Community Forum](https://www.odoo.com/forum)
- **Docker**: Check [Docker Documentation](https://docs.docker.com/)
