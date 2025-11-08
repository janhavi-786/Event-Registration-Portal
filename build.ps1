param(
  [string]$TomcatLib = "c:\apache-tomcat-10.1.48\lib",
  [string]$MysqlJar = ""
)

$ErrorActionPreference = 'Stop'

$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Src = Join-Path $Here 'WEB-INF\src'
$Out = Join-Path $Here 'WEB-INF\classes'

if (-not (Test-Path $Out)) { New-Item -ItemType Directory -Force -Path $Out | Out-Null }

$ServletApi = Join-Path $TomcatLib 'servlet-api.jar'
if (-not (Test-Path $ServletApi)) {
  Write-Error "Could not find servlet-api.jar at $ServletApi. Set -TomcatLib to your Tomcat lib folder."
}

if (-not $MysqlJar) {
  $cand = Get-ChildItem -Path $TomcatLib -Filter '*mysql*.jar' -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($cand) { $MysqlJar = $cand.FullName }
}

if (-not $MysqlJar) {
  Write-Warning 'MySQL Connector/J not found. Place mysql-connector-j-8.x.x.jar in Tomcat lib or pass -MysqlJar. Build will proceed but DB code may not run.'
}

$Classpath = if ($MysqlJar) { "$ServletApi;$MysqlJar" } else { "$ServletApi" }

$JavaFiles = Get-ChildItem -Path $Src -Recurse -Filter '*.java' | Select-Object -ExpandProperty FullName
if (-not $JavaFiles) { Write-Error "No Java sources found under $Src" }

$Javac = 'javac'
if ($env:JAVA_HOME) {
  $J = Join-Path $env:JAVA_HOME 'bin\javac.exe'
  if (Test-Path $J) { $Javac = $J }
}

Write-Host "Compiling $(($JavaFiles | Measure-Object).Count) sources..." -ForegroundColor Cyan
& $Javac -cp $Classpath -d $Out $JavaFiles

Write-Host 'Build complete. Restart Tomcat to pick up changes.' -ForegroundColor Green
