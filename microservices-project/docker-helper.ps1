# Microservices Docker Helper Script (PowerShell)
# Usage: .\docker-helper.ps1 [command]

param(
    [Parameter(Mandatory=$false)]
    [string]$Command = "help"
)

$ProjectName = "microservices-project"
$ComposeFile = "docker-compose.yml"
$DevComposeFile = "docker-compose.dev.yml"

# Color codes
$ColorInfo = "Cyan"
$ColorSuccess = "Green"
$ColorWarning = "Yellow"
$ColorError = "Red"

function Write-Info {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor $ColorInfo
}

function Write-Success {
    param([string]$Message)
    Write-Host "[SUCCESS] $Message" -ForegroundColor $ColorSuccess
}

function Write-Warning {
    param([string]$Message)
    Write-Host "[WARNING] $Message" -ForegroundColor $ColorWarning
}

function Write-Error2 {
    param([string]$Message)
    Write-Host "[ERROR] $Message" -ForegroundColor $ColorError
}

function Show-Help {
    Write-Host @"
Microservices Docker Helper

Usage: .\docker-helper.ps1 [command]

Commands:
  build          - Build all Docker images
  up             - Start all services (docker-compose up)
  down           - Stop all services (docker-compose down)
  logs           - View logs from all services
  ps             - Show running containers status
  restart        - Restart all services
  clean          - Stop and remove all containers, images, and volumes
  rebuild        - Rebuild images and restart services
  dev-up         - Start services in development mode
  dev-down       - Stop development mode services
  status         - Check services health status
  test-api       - Test API endpoints
  bash-eureka    - Open shell in eureka-server container
  bash-config    - Open shell in config-server container
  bash-user      - Open shell in user-service container
  bash-gateway   - Open shell in api-gateway container
  prune          - Remove unused Docker resources
  help           - Show this help message

Examples:
  .\docker-helper.ps1 build
  .\docker-helper.ps1 up
  .\docker-helper.ps1 logs
  .\docker-helper.ps1 dev-up
  .\docker-helper.ps1 test-api

"@ -ForegroundColor Cyan
}

function Build-Images {
    Write-Info "Building all Docker images..."
    docker-compose -p $ProjectName build
    if ($LASTEXITCODE -eq 0) {
        Write-Success "All images built successfully!"
    } else {
        Write-Error2 "Build failed!"
        exit 1
    }
}

function Start-Services {
    Write-Info "Starting all services..."
    docker-compose -p $ProjectName up -d
    if ($LASTEXITCODE -eq 0) {
        Write-Success "All services started!"
        Write-Info "Waiting for services to be ready..."
        Start-Sleep -Seconds 5
        Show-Status
    } else {
        Write-Error2 "Failed to start services!"
        exit 1
    }
}

function Stop-Services {
    Write-Info "Stopping all services..."
    docker-compose -p $ProjectName down
    if ($LASTEXITCODE -eq 0) {
        Write-Success "All services stopped!"
    } else {
        Write-Error2 "Failed to stop services!"
        exit 1
    }
}

function View-Logs {
    Write-Info "Showing logs (press Ctrl+C to exit)..."
    docker-compose -p $ProjectName logs -f
}

function Show-Status {
    Write-Host ""
    Write-Info "Service Status:"
    docker-compose -p $ProjectName ps
    Write-Host ""
    Write-Info "Service URLs:"
    Write-Host "  Eureka: http://localhost:8761" -ForegroundColor Blue
    Write-Host "  Config Server: http://localhost:8888" -ForegroundColor Blue
    Write-Host "  API Gateway: http://localhost:8080" -ForegroundColor Blue
    Write-Host "  User Service: http://localhost:8081" -ForegroundColor Blue
    Write-Host ""
}

function Restart-Services {
    Write-Info "Restarting all services..."
    docker-compose -p $ProjectName restart
    Write-Success "All services restarted!"
}

function Clean-All {
    Write-Warning "This will remove all containers, images, and volumes!"
    $response = Read-Host "Are you sure? (y/n)"
    
    if ($response -eq "y" -or $response -eq "Y") {
        Write-Info "Stopping containers..."
        docker-compose -p $ProjectName down -v
        
        Write-Info "Removing images..."
        docker rmi -f "microservices-project-eureka-server" "microservices-project-config-server" "microservices-project-api-gateway" "microservices-project-user-service" 2>$null
        
        Write-Success "Cleanup completed!"
    } else {
        Write-Info "Cleanup cancelled"
    }
}

function Rebuild-Services {
    Write-Info "Rebuilding all services..."
    docker-compose -p $ProjectName down
    docker-compose -p $ProjectName up -d --build
    Write-Success "Services rebuilt and started!"
    Start-Sleep -Seconds 5
    Show-Status
}

function Dev-Up {
    Write-Info "Starting services in development mode..."
    docker-compose -p $ProjectName -f $DevComposeFile up -d
    Write-Success "Development services started!"
    Start-Sleep -Seconds 3
    Show-Status
}

function Dev-Down {
    Write-Info "Stopping development mode services..."
    docker-compose -p $ProjectName -f $DevComposeFile down
    Write-Success "Development services stopped!"
}

function Check-Health {
    Write-Info "Checking service health..."
    Write-Host ""
    
    # Eureka
    $eureka = try { (Invoke-WebRequest -Uri "http://localhost:8761/actuator/health" -TimeoutSec 3).StatusCode -eq 200 } catch { $false }
    if ($eureka) {
        Write-Success "Eureka Server: Healthy"
    } else {
        Write-Error2 "Eureka Server: Unavailable"
    }
    
    # Config Server
    $config = try { (Invoke-WebRequest -Uri "http://localhost:8888/actuator/health" -TimeoutSec 3).StatusCode -eq 200 } catch { $false }
    if ($config) {
        Write-Success "Config Server: Healthy"
    } else {
        Write-Error2 "Config Server: Unavailable"
    }
    
    # User Service
    $user = try { (Invoke-WebRequest -Uri "http://localhost:8081/api/users/health" -TimeoutSec 3).StatusCode -eq 200 } catch { $false }
    if ($user) {
        Write-Success "User Service: Healthy"
    } else {
        Write-Error2 "User Service: Unavailable"
    }
    
    # API Gateway
    $gateway = try { (Invoke-WebRequest -Uri "http://localhost:8080/actuator/health" -TimeoutSec 3).StatusCode -eq 200 } catch { $false }
    if ($gateway) {
        Write-Success "API Gateway: Healthy"
    } else {
        Write-Error2 "API Gateway: Unavailable"
    }
}

function Test-API {
    Write-Info "Testing API endpoints..."
    Write-Host ""
    
    # Health check
    Write-Info "Testing User Service health..."
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/api/users/health" -TimeoutSec 5
        Write-Host $response.Content -ForegroundColor Green
    } catch {
        Write-Error2 "User Service is not responding"
    }
    
    Write-Host ""
    Write-Host ""
    
    # Get all users
    Write-Info "Getting all users..."
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/api/users" -TimeoutSec 5
        Write-Host $response.Content -ForegroundColor Green
    } catch {
        Write-Error2 "Could not fetch users"
    }
    
    Write-Host ""
    Write-Host ""
    
    # Create user
    Write-Info "Creating a test user..."
    $body = @{
        name = "Test User"
        email = "test@example.com"
        phone = "1234567890"
        address = "123 Test St"
    } | ConvertTo-Json
    
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8080/api/users" -Method POST -ContentType "application/json" -Body $body -TimeoutSec 5
        Write-Host $response.Content -ForegroundColor Green
    } catch {
        Write-Error2 "Could not create user"
    }
}

function Open-Bash {
    param([string]$Service)
    Write-Info "Opening shell in $Service container..."
    docker-compose -p $ProjectName exec $Service sh
}

function Prune-Resources {
    Write-Warning "This will remove all unused Docker resources!"
    $response = Read-Host "Are you sure? (y/n)"
    
    if ($response -eq "y" -or $response -eq "Y") {
        Write-Info "Pruning Docker resources..."
        docker system prune -f
        Write-Success "Pruning completed!"
    } else {
        Write-Info "Pruning cancelled"
    }
}

# Main script logic
switch ($Command.ToLower()) {
    "build" { Build-Images }
    "up" { Build-Images; Start-Services }
    "down" { Stop-Services }
    "logs" { View-Logs }
    "ps" { Show-Status }
    "restart" { Restart-Services }
    "clean" { Clean-All }
    "rebuild" { Rebuild-Services }
    "dev-up" { Dev-Up }
    "dev-down" { Dev-Down }
    "status" { Check-Health }
    "test-api" { Test-API }
    "bash-eureka" { Open-Bash "eureka-server" }
    "bash-config" { Open-Bash "config-server" }
    "bash-user" { Open-Bash "user-service" }
    "bash-gateway" { Open-Bash "api-gateway" }
    "prune" { Prune-Resources }
    "help" { Show-Help }
    default {
        Write-Error2 "Unknown command: $Command"
        Write-Host ""
        Show-Help
        exit 1
    }
}
