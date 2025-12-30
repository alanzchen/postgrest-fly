# PostgREST on Fly.io

This repository contains the configuration to deploy [PostgREST](https://postgrest.org/) on [Fly.io](https://fly.io/).

## Features

- **Authenticated by Default**: Anonymous access is disabled. All requests require a valid JWT.
- **Health Checks**: Configured to use a TCP check on the API port to ensure Fly routing works even when the API returns 401.
- **IPv6 Support**: Configured to listen on IPv6 (`::`), which is required for Fly internal networking.
- **Admin Server**: The PostgREST admin server is enabled on port 3001 for internal metrics/live checks.

## Prerequisites

- [Fly CLI](https://fly.io/docs/hands-on/install-flyctl/) installed and authenticated.
- A PostgreSQL database (e.g., Fly Postgres, Retool DB, Neon, Supabase).

## Deployment

1.  **Clone this repository:**
    ```bash
    git clone <your-repo-url>
    cd postgrest-fly
    ```

2.  **Initialize/Launch app:**
    If you haven't created the app on Fly yet:
    ```bash
    fly launch
    ```
    *Note: Say "No" to adding a Postgres database if you already have one. Say "No" to deploying now.*

3.  **Set Secrets:**
    You must configure the database URI and a JWT secret.
    ```bash
    # Generate a random 32-char secret
    openssl rand -base64 32

    # Set secrets
    fly secrets set \
      PGRST_DB_URI='postgres://user:pass@host:5432/dbname?sslmode=require' \
      PGRST_DB_SCHEMAS='public' \
      PGRST_JWT_SECRET='<your-generated-secret>'
    ```

4.  **Deploy:**
    ```bash
    fly deploy
    ```

## Database Configuration (Roles)

To use role-based access control, create the roles in your database:

```sql
-- Create Roles
CREATE ROLE readonly_user NOLOGIN;
CREATE ROLE full_access_user NOLOGIN;

-- Grant Permissions
GRANT USAGE ON SCHEMA public TO readonly_user;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly_user;

GRANT USAGE ON SCHEMA public TO full_access_user;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO full_access_user;

-- Allow Authenticator to switch roles (replace 'v0' with your connection user)
GRANT readonly_user TO v0;
GRANT full_access_user TO v0;
```

## Generating Tokens

You can generate JWTs using any JWT generator (like [jwt.io](https://jwt.io) or a script) using the `HS256` algorithm and your `PGRST_JWT_SECRET`.

**Example Payload:**
```json
{
  "role": "readonly_user"
}
```

