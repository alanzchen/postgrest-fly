# syntax=docker/dockerfile:1
FROM postgrest/postgrest:v14.2 AS source

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y \
    libpq5 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=source /bin/postgrest /usr/local/bin/postgrest
COPY --chmod=755 entrypoint.sh /entrypoint.sh

EXPOSE 3000
ENTRYPOINT ["/entrypoint.sh"]
