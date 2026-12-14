# darky-social-infra

Infrastructure and database setup for **Darky**, a blogging social network: Docker Compose orchestration, Nginx reverse proxy with TLS, and the MySQL and MongoDB initialization scripts.

> **Team project.** Darky was started by [FoxowDV](https://github.com/FoxowDV), who owns the original repositories and wrote most of this infrastructure. This is a snapshot published with his permission as context for my backend work. It has no history and no credentials.

## Contents
```
docker-compose.yml            backend, frontend and nginx services
nginx/nginx.conf              reverse proxy
generate-self-sign-ssl.sh     self-signed certificate for local HTTPS
darky-databases/
  mysql-init/                 schema, users and stored procedures
                              (users, profile, posts, followers, reactions,
                               bookmarks, notifications, reports, admin, tags)
  mongodb-init/               MongoDB initialization for post content
```

## Architecture
- **Backend:** Go REST API, see [darky-social-backend](https://github.com/AlexCream/darky-social-backend)
- **Frontend:** web client (original repository is private)
- **Data:** MySQL for relational data through stored procedures, MongoDB for post content
- **Proxy:** Nginx in front of the services, with HTTPS

## Notes on this copy
- Passwords and server addresses were replaced with placeholders (`CHANGE_ME`, `db-host`).
- The SQL data dump, the project documents (they contain personal contact data) and the git submodules from the original repository are not included.

## Running locally
```bash
./generate-self-sign-ssl.sh
docker-compose build
docker-compose up
# remove containers and volumes
docker-compose down -v
```
