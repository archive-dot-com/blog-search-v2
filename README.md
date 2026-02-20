# Blog Search v2

A Rails 8 blog search application backed by PostgreSQL.

## Requirements

- Ruby 3.2.8
- Docker & Docker Compose

---

## Option 1: Full Docker

Everything runs in containers — no local Ruby or PostgreSQL installation needed.

**Start all services:**

```bash
docker-compose up --build
```

**Run migrations and seed data (first time or after schema changes):**

```bash
docker-compose exec application bundle exec rails db:create db:migrate db:seed
```

The app is available at [http://localhost:3000](http://localhost:3000).

**Stop:**

```bash
docker-compose down
```

---

## Option 2: Hybrid — Ruby on host, PostgreSQL in Docker

Run only the database in Docker and the Rails server locally. Useful for faster feedback and native debugging.

**1. Start the database:**

```bash
docker-compose up postgres
```

**2. Copy the example env file and configure it:**

```bash
cp .env.example .env   # if it exists, otherwise .env is already provided
```

`.env` should contain:

```
DATABASE_URL=postgres://postgres:postgres@localhost:5432/app_development
```

**3. Install dependencies:**

```bash
bundle install
```

**4. Create, migrate, and seed the database:**

```bash
rails db:create db:migrate db:seed
```

**5. Start the Rails server:**

```bash
rails server
```

The app is available at [http://localhost:3000](http://localhost:3000).

