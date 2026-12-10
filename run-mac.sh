#!/bin/bash
# Runs the Dawra website on a Mac: SQL Server 2022 in Docker + the ASP.NET site with .NET 10.
# Usage:  ./run-mac.sh          start (creates and seeds the database the first time)
#         ./run-mac.sh --reset  rebuild the database from the scripts and the seed, then start
set -e
cd "$(dirname "$0")"

command -v docker >/dev/null || { echo "Docker Desktop is needed: https://www.docker.com/products/docker-desktop/"; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker Desktop is installed but not running. Open it, wait for it to start, then run this again."; exit 1; }
command -v dotnet >/dev/null || { echo ".NET 10 SDK is needed: https://dotnet.microsoft.com/download/dotnet/10.0"; exit 1; }

DB=LocalDeliveryMarketplace_Team_00
PW='Dawra!Local2026'
PORT=14333
NAME=dawra-sql
SQLCMD=(docker exec -i "$NAME" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$PW" -C -b)

if ! docker ps -a --format '{{.Names}}' | grep -qx "$NAME"; then
  echo "Creating the SQL Server container (first run downloads about 1.5 GB)..."
  docker run -d --name "$NAME" --platform linux/amd64 -e ACCEPT_EULA=Y -e MSSQL_SA_PASSWORD="$PW" -p "$PORT:1433" \
    mcr.microsoft.com/mssql/server:2022-latest >/dev/null
fi
docker start "$NAME" >/dev/null

echo -n "Waiting for SQL Server"
for i in $(seq 1 60); do
  if "${SQLCMD[@]}" -Q "SELECT 1" >/dev/null 2>&1; then break; fi
  echo -n "."; sleep 2
  [ "$i" = 60 ] && { echo; echo "SQL Server did not start. Check Docker Desktop."; exit 1; }
done
echo " ready."

if [ "$1" = "--reset" ]; then
  "${SQLCMD[@]}" -Q "IF DB_ID('$DB') IS NOT NULL BEGIN ALTER DATABASE $DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE $DB; END" >/dev/null
fi
if [ -z "$("${SQLCMD[@]}" -h -1 -Q "SET NOCOUNT ON; SELECT name FROM sys.databases WHERE name='$DB'" | tr -d '[:space:]')" ]; then
  echo "Creating the database: given script, then seed_data.sql, then Team_89.sql..."
  "${SQLCMD[@]}" < database/MS3_Database_Solution.sql >/dev/null
  sed "s/LocalDeliveryMarketplace_Team_XX/$DB/" database/seed_data.sql | "${SQLCMD[@]}" >/dev/null
  "${SQLCMD[@]}" < database/Team_89.sql >/dev/null
  echo "Database ready. Super Admin: mona.hassan / Pass@001"
fi

export ConnectionStrings__Marketplace="Server=localhost,$PORT;Database=$DB;User Id=sa;Password=$PW;TrustServerCertificate=True"
(sleep 8; open "http://localhost:5089") &
echo "Starting the website at http://localhost:5089 (press Ctrl+C to stop)..."
dotnet run --project Marketplace.csproj --urls http://localhost:5089
