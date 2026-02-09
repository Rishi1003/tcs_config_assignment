#!/bin/bash

# Microservices Docker Helper Script
# Usage: ./docker-helper.sh [command]

set -e

PROJECT_NAME="microservices-project"
COMPOSE_FILE="docker-compose.yml"
DEV_COMPOSE_FILE="docker-compose.dev.yml"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Show help
show_help() {
    cat << EOF
${BLUE}Microservices Docker Helper${NC}

Usage: ./docker-helper.sh [command]

Commands:
  ${GREEN}build${NC}          - Build all Docker images
  ${GREEN}up${NC}             - Start all services (docker-compose up)
  ${GREEN}down${NC}           - Stop all services (docker-compose down)
  ${GREEN}logs${NC}           - View logs from all services
  ${GREEN}ps${NC}             - Show running containers status
  ${GREEN}restart${NC}        - Restart all services
  ${GREEN}clean${NC}          - Stop and remove all containers, images, and volumes
  ${GREEN}rebuild${NC}        - Rebuild images and restart services
  ${GREEN}dev-up${NC}         - Start services in development mode
  ${GREEN}dev-down${NC}       - Stop development mode services
  ${GREEN}status${NC}         - Check services health status
  ${GREEN}test-api${NC}       - Test API endpoints
  ${GREEN}bash-eureka${NC}    - Open bash in eureka-server container
  ${GREEN}bash-config${NC}    - Open bash in config-server container
  ${GREEN}bash-user${NC}      - Open bash in user-service container
  ${GREEN}bash-gateway${NC}   - Open bash in api-gateway container
  ${GREEN}prune${NC}          - Remove unused Docker resources
  ${GREEN}help${NC}           - Show this help message

Examples:
  ./docker-helper.sh build
  ./docker-helper.sh up
  ./docker-helper.sh logs
  ./docker-helper.sh dev-up
  ./docker-helper.sh test-api

EOF
}

# Build all images
build_images() {
    print_info "Building all Docker images..."
    docker-compose -p "$PROJECT_NAME" build
    print_success "All images built successfully!"
}

# Start services
start_services() {
    print_info "Starting all services..."
    docker-compose -p "$PROJECT_NAME" up -d
    print_success "All services started!"
    print_info "Waiting for services to be ready..."
    sleep 5
    show_status
}

# Stop services
stop_services() {
    print_info "Stopping all services..."
    docker-compose -p "$PROJECT_NAME" down
    print_success "All services stopped!"
}

# View logs
view_logs() {
    print_info "Showing logs (press Ctrl+C to exit)..."
    docker-compose -p "$PROJECT_NAME" logs -f
}

# Show status
show_status() {
    print_info "Service Status:"
    docker-compose -p "$PROJECT_NAME" ps
    echo ""
    print_info "Service URLs:"
    echo "  Eureka: ${BLUE}http://localhost:8761${NC}"
    echo "  Config Server: ${BLUE}http://localhost:8888${NC}"
    echo "  API Gateway: ${BLUE}http://localhost:8080${NC}"
    echo "  User Service: ${BLUE}http://localhost:8081${NC}"
}

# Restart services
restart_services() {
    print_info "Restarting all services..."
    docker-compose -p "$PROJECT_NAME" restart
    print_success "All services restarted!"
}

# Clean up
clean_all() {
    print_warning "This will remove all containers, images, and volumes!"
    read -p "Are you sure? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Stopping containers..."
        docker-compose -p "$PROJECT_NAME" down -v
        print_info "Removing images..."
        docker rmi -f microservices-project-eureka-server microservices-project-config-server microservices-project-api-gateway microservices-project-user-service 2>/dev/null || true
        print_success "Cleanup completed!"
    else
        print_info "Cleanup cancelled"
    fi
}

# Rebuild and restart
rebuild_services() {
    print_info "Rebuilding all services..."
    docker-compose -p "$PROJECT_NAME" down
    docker-compose -p "$PROJECT_NAME" up -d --build
    print_success "Services rebuilt and started!"
    sleep 5
    show_status
}

# Start in development mode
dev_up() {
    print_info "Starting services in development mode..."
    docker-compose -p "$PROJECT_NAME" -f "$DEV_COMPOSE_FILE" up -d
    print_success "Development services started!"
    sleep 3
    show_status
}

# Stop development mode
dev_down() {
    print_info "Stopping development mode services..."
    docker-compose -p "$PROJECT_NAME" -f "$DEV_COMPOSE_FILE" down
    print_success "Development services stopped!"
}

# Check health status
check_health() {
    print_info "Checking service health..."
    echo ""
    
    # Eureka
    if curl -s http://localhost:8761/actuator/health > /dev/null 2>&1; then
        print_success "Eureka Server: Healthy"
    else
        print_error "Eureka Server: Unavailable"
    fi
    
    # Config Server
    if curl -s http://localhost:8888/actuator/health > /dev/null 2>&1; then
        print_success "Config Server: Healthy"
    else
        print_error "Config Server: Unavailable"
    fi
    
    # User Service
    if curl -s http://localhost:8081/api/users/health > /dev/null 2>&1; then
        print_success "User Service: Healthy"
    else
        print_error "User Service: Unavailable"
    fi
    
    # API Gateway
    if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
        print_success "API Gateway: Healthy"
    else
        print_error "API Gateway: Unavailable"
    fi
}

# Test API endpoints
test_api() {
    print_info "Testing API endpoints..."
    echo ""
    
    # Health check
    print_info "Testing User Service health..."
    curl -s http://localhost:8080/api/users/health
    echo ""
    echo ""
    
    # Get all users
    print_info "Getting all users..."
    curl -s http://localhost:8080/api/users | jq . 2>/dev/null || curl -s http://localhost:8080/api/users
    echo ""
    echo ""
    
    # Create user
    print_info "Creating a test user..."
    curl -s -X POST http://localhost:8080/api/users \
      -H "Content-Type: application/json" \
      -d '{
        "name": "Test User",
        "email": "test@example.com",
        "phone": "1234567890",
        "address": "123 Test St"
      }' | jq . 2>/dev/null || echo "User creation request sent"
    echo ""
}

# Open bash in container
bash_shell() {
    local service=$1
    print_info "Opening bash in $service container..."
    docker-compose -p "$PROJECT_NAME" exec "$service" sh
}

# Remove unused resources
prune_resources() {
    print_warning "This will remove all unused Docker resources!"
    read -p "Are you sure? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Pruning Docker resources..."
        docker system prune -f
        print_success "Pruning completed!"
    else
        print_info "Pruning cancelled"
    fi
}

# Main script logic
case "${1:-help}" in
    build)
        build_images
        ;;
    up)
        build_images
        start_services
        ;;
    down)
        stop_services
        ;;
    logs)
        view_logs
        ;;
    ps)
        show_status
        ;;
    restart)
        restart_services
        ;;
    clean)
        clean_all
        ;;
    rebuild)
        rebuild_services
        ;;
    dev-up)
        dev_up
        ;;
    dev-down)
        dev_down
        ;;
    status)
        check_health
        ;;
    test-api)
        test_api
        ;;
    bash-eureka)
        bash_shell "eureka-server"
        ;;
    bash-config)
        bash_shell "config-server"
        ;;
    bash-user)
        bash_shell "user-service"
        ;;
    bash-gateway)
        bash_shell "api-gateway"
        ;;
    prune)
        prune_resources
        ;;
    help)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
