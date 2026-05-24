# de-linux-mini

Bash ETL pipeline: downloads exchange rates from the NBU public API and loads them into PostgreSQL daily.

## Flow

```
NBU API → curl → /tmp/rates.json → jq → /tmp/rates.csv → \copy → PostgreSQL
```

## Infrastructure

Docker containers:
- `pg-sandbox` — PostgreSQL 16, port 5432
- `pgadmin` — pgAdmin 4, port 5050

## Database Structure

```
database:  sandbox
schema:    practice
table:     rates_raw

columns:
  cc         text        — currency code (USD, EUR)
  rate       numeric     — exchange rate to UAH
  dt         text        — rate date from API
  loaded_at  timestamptz — load timestamp (DEFAULT now())
```

## How to Run

```bash
cp .env.example .env      # fill in your passwords
docker compose up -d
chmod +x load_rates.sh
./load_rates.sh
```

## Troubleshooting

**Permission denied on script execution**
```bash
chmod +x load_rates.sh
```

**`\copy` fails with "file not found"**
`\copy FROM '/path/file.csv'` looks for the file inside the container, not on the host.
Use STDIN instead: `cat file.csv | docker exec -i pg-sandbox psql -c "\copy ... FROM STDIN CSV"`

**`jq` produces malformed CSV**
Without `-r`, `jq` wraps output in JSON quotes. Always use `jq -r '... | @csv'` when writing to a CSV file.

**Container not running**
```bash
docker compose up -d
docker ps | grep pg-sandbox
```
