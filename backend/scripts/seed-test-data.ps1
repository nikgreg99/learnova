$ErrorActionPreference = 'Stop'

$repositoryRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$composeFile = Join-Path $repositoryRoot 'docker-compose.yaml'
$sqlFile = Join-Path $PSScriptRoot 'seed-test-data.sql'

$runningServices = & docker compose --file $composeFile ps --status running --services postgres
if ($LASTEXITCODE -ne 0) {
    throw 'Could not query Docker Compose. Ensure Docker is installed and running.'
}
if ($runningServices -notcontains 'postgres') {
    throw 'The local postgres service is not running. Start the local Docker Compose stack first.'
}

$sql = Get-Content -Path $sqlFile -Raw -Encoding UTF8
$sql | & docker compose --file $composeFile exec --no-TTY postgres sh -c 'psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
if ($LASTEXITCODE -ne 0) {
    throw 'Could not apply test data. Check the database output above.'
}

Write-Host 'Local test data is ready.'
