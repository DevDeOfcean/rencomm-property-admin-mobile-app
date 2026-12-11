# Clean and ensure essential paths (Flutter, Git, Windows System32) are present without duplicates
$requiredPaths = @(
    "C:\src\flutter\flutter\bin",
    "C:\src\flutter\bin",
    "C:\Program Files\Git\cmd",
    "C:\WINDOWS\system32",
    "C:\WINDOWS",
    "C:\WINDOWS\System32\Wbem",
    "C:\WINDOWS\System32\WindowsPowerShell\v1.0"
)

$userPath = [System.Environment]::GetEnvironmentVariable("Path", "User")
$machinePath = [System.Environment]::GetEnvironmentVariable("Path", "Machine")

$allEntries = $requiredPaths + ($userPath -split ';') + ($machinePath -split ';') + ($env:Path -split ';')
$uniqueEntries = $allEntries | Where-Object { [string]::IsNullOrWhiteSpace($_) -eq $false } | Select-Object -Unique
$env:Path = $uniqueEntries -join ';'

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Could not locate 'flutter.bat' on your system." -ForegroundColor Red
    exit 1
}

Write-Host "Setting up direct USB tunnel..." -ForegroundColor Yellow
$adbPath = "C:\Users\BEST\AppData\Local\Android\Sdk\platform-tools\adb.exe"
if (-not (Test-Path $adbPath)) {
    $adbPath = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
}
if (-not (Test-Path $adbPath)) {
    $adbPath = "adb"
}

try {
    & $adbPath start-server
    if ($LASTEXITCODE -ne 0) {
        throw "ADB server could not start (exit code $LASTEXITCODE)."
    }

    & $adbPath reverse tcp:5001 tcp:5001
    if ($LASTEXITCODE -eq 0) {
        Write-Host "USB reverse tunnel established for port 5001." -ForegroundColor Green
    } else {
        Write-Warning "USB reverse tunnel failed. The app will need the configured Wi-Fi fallback."
    }
} catch {
    Write-Error "Could not configure ADB: $_"
    exit 1
}

$healthUrl = "http://127.0.0.1:5001/health"
$backendReady = $false
for ($attempt = 1; $attempt -le 90; $attempt++) {
    try {
        $health = Invoke-WebRequest -Uri $healthUrl -UseBasicParsing -TimeoutSec 3
        if ($health.StatusCode -eq 200) {
            $backendReady = $true
            break
        }
    } catch {
        Start-Sleep -Seconds 2
    }
}

if (-not $backendReady) {
    Write-Error "Backend is not healthy at $healthUrl. Run '.\run_backend.ps1' from the backend folder, then launch the app again."
    exit 1
}

$wifiAddress = Get-NetIPAddress -AddressFamily IPv4 -InterfaceAlias "Wi-Fi" -ErrorAction SilentlyContinue |
    Where-Object { $_.AddressState -eq "Preferred" -and $_.IPAddress -notlike "169.254.*" } |
    Select-Object -First 1 -ExpandProperty IPAddress
$flutterArgs = @("run")
if ($wifiAddress) {
    $wifiServerUrl = "http://${wifiAddress}:5001"
    $flutterArgs += "--dart-define=API_WIFI_SERVER_URL=$wifiServerUrl"
    Write-Host "Wi-Fi API fallback configured for $wifiServerUrl." -ForegroundColor Green
} else {
    Write-Warning "No active Wi-Fi IPv4 address found; the app will use its default Wi-Fi fallback."
}

Write-Host "Starting Property Admin Mobile App on connected device..." -ForegroundColor Cyan
& flutter @flutterArgs
