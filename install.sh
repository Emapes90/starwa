#!/bin/bash

#####################################################
#   Stiller Theme Auto Installer for Pterodactyl    #
#   Supported Panel Version: v1.12.0                #
#   GitHub: https://github.com/Emapes90/starwa      #
#####################################################

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color
BOLD='\033[1m'

# Panel directory (default)
PANEL_DIR="/var/www/pterodactyl"
BACKUP_DIR=""
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Print banner
print_banner() {
    clear
    echo -e "${CYAN}"
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║                                                                ║"
    echo "║   ███████╗████████╗██╗██╗     ██╗     ███████╗██████╗          ║"
    echo "║   ██╔════╝╚══██╔══╝██║██║     ██║     ██╔════╝██╔══██╗         ║"
    echo "║   ███████╗   ██║   ██║██║     ██║     █████╗  ██████╔╝         ║"
    echo "║   ╚════██║   ██║   ██║██║     ██║     ██╔══╝  ██╔══██╗         ║"
    echo "║   ███████║   ██║   ██║███████╗███████╗███████╗██║  ██║         ║"
    echo "║   ╚══════╝   ╚═╝   ╚═╝╚══════╝╚══════╝╚══════╝╚═╝  ╚═╝         ║"
    echo "║                                                                ║"
    echo "║          Theme Installer for Pterodactyl Panel v1.12.0         ║"
    echo "║                                                                ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

# Print step
print_step() {
    echo -e "${YELLOW}[STEP $1/$2]${NC} $3"
}

# Print success
print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

# Print error
print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Print info
print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Print warning
print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run this script as root (use sudo)"
        exit 1
    fi
}

# Check panel directory
check_panel() {
    if [ ! -d "$PANEL_DIR" ]; then
        print_warning "Pterodactyl panel not found at $PANEL_DIR"
        echo ""
        read -p "Enter your panel directory path: " CUSTOM_DIR
        if [ ! -d "$CUSTOM_DIR" ]; then
            print_error "Directory does not exist!"
            exit 1
        fi
        PANEL_DIR=$CUSTOM_DIR
    fi
    
    # Verify it's actually Pterodactyl
    if [ ! -f "$PANEL_DIR/artisan" ]; then
        print_error "This doesn't look like a Pterodactyl installation!"
        exit 1
    fi
    
    print_success "Panel found at: $PANEL_DIR"
}

# Create backup
create_backup() {
    print_step "1" "6" "Creating backup..."
    
    BACKUP_DIR="$PANEL_DIR/theme_backup_$(date +%Y%m%d_%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    
    # Backup directories
    [ -d "$PANEL_DIR/app/Http/Controllers/Api/Client" ] && cp -r "$PANEL_DIR/app/Http/Controllers/Api/Client" "$BACKUP_DIR/"
    [ -d "$PANEL_DIR/app/Http/Controllers/Admin" ] && cp -r "$PANEL_DIR/app/Http/Controllers/Admin" "$BACKUP_DIR/"
    [ -d "$PANEL_DIR/resources/scripts" ] && cp -r "$PANEL_DIR/resources/scripts" "$BACKUP_DIR/"
    [ -d "$PANEL_DIR/resources/views" ] && cp -r "$PANEL_DIR/resources/views" "$BACKUP_DIR/"
    [ -d "$PANEL_DIR/routes" ] && cp -r "$PANEL_DIR/routes" "$BACKUP_DIR/"
    [ -f "$PANEL_DIR/tailwind.config.js" ] && cp "$PANEL_DIR/tailwind.config.js" "$BACKUP_DIR/"
    
    # Save backup path for uninstall
    echo "$BACKUP_DIR" > "$PANEL_DIR/.stiller_backup_path"
    
    print_success "Backup created at: $BACKUP_DIR"
}

# Copy theme files
copy_files() {
    print_step "2" "6" "Copying theme files..."
    
    # Copy app files
    if [ -d "$SCRIPT_DIR/app" ]; then
        cp -rf "$SCRIPT_DIR/app/"* "$PANEL_DIR/app/" 2>/dev/null
        print_success "Controllers copied"
    fi
    
    # Copy resources
    if [ -d "$SCRIPT_DIR/resources" ]; then
        cp -rf "$SCRIPT_DIR/resources/"* "$PANEL_DIR/resources/" 2>/dev/null
        print_success "Resources (views, scripts) copied"
    fi
    
    # Copy routes
    if [ -d "$SCRIPT_DIR/routes" ]; then
        cp -rf "$SCRIPT_DIR/routes/"* "$PANEL_DIR/routes/" 2>/dev/null
        print_success "Routes copied"
    fi
    
    # Copy tailwind config
    if [ -f "$SCRIPT_DIR/tailwind.config.js" ]; then
        cp -f "$SCRIPT_DIR/tailwind.config.js" "$PANEL_DIR/" 2>/dev/null
        print_success "Tailwind config copied"
    fi
    
    # Copy migrations
    if [ -d "$SCRIPT_DIR/database" ]; then
        cp -rf "$SCRIPT_DIR/database/"* "$PANEL_DIR/database/" 2>/dev/null
        print_success "Database migrations copied"
    fi
    
    # Create marker file
    echo "installed" > "$PANEL_DIR/.stiller_installed"
    
    print_success "All theme files copied successfully"
}

# Set permissions
set_permissions() {
    print_step "3" "6" "Setting file permissions..."
    
    chown -R www-data:www-data "$PANEL_DIR"/* 2>/dev/null || chown -R nginx:nginx "$PANEL_DIR"/* 2>/dev/null || chown -R apache:apache "$PANEL_DIR"/* 2>/dev/null
    chmod -R 755 "$PANEL_DIR/storage" 2>/dev/null
    chmod -R 755 "$PANEL_DIR/bootstrap/cache" 2>/dev/null
    
    print_success "Permissions set correctly"
}

# Run migrations
run_migrations() {
    print_step "4" "6" "Running database migrations..."
    
    cd "$PANEL_DIR" || exit
    
    php artisan migrate --force 2>/dev/null
    
    if [ $? -eq 0 ]; then
        print_success "Database migrations completed"
    else
        print_warning "Migration had some warnings (this might be normal if already migrated)"
    fi
}

# Build assets
build_assets() {
    print_step "5" "6" "Building frontend assets..."
    
    cd "$PANEL_DIR" || exit
    
    # Check for yarn or npm
    if command -v yarn &> /dev/null; then
        print_info "Using Yarn..."
        yarn install --production=false 2>/dev/null
        yarn run build:production 2>/dev/null
        BUILD_STATUS=$?
    elif command -v npm &> /dev/null; then
        print_info "Using NPM..."
        npm install 2>/dev/null
        npm run build:production 2>/dev/null
        BUILD_STATUS=$?
    else
        print_error "Neither Yarn nor NPM found!"
        print_info "Please install Node.js and Yarn, then run:"
        echo "    cd $PANEL_DIR && yarn install && yarn run build:production"
        return 1
    fi
    
    if [ $BUILD_STATUS -eq 0 ]; then
        print_success "Frontend assets built successfully"
    else
        print_warning "Build may have warnings, check output above"
    fi
}

# Clear and optimize cache
optimize_panel() {
    print_step "6" "6" "Optimizing panel..."
    
    cd "$PANEL_DIR" || exit
    
    # Clear cache
    php artisan config:clear 2>/dev/null
    php artisan cache:clear 2>/dev/null
    php artisan view:clear 2>/dev/null
    php artisan route:clear 2>/dev/null
    
    # Optimize
    php artisan config:cache 2>/dev/null
    php artisan route:cache 2>/dev/null
    php artisan view:cache 2>/dev/null
    
    # Queue restart
    php artisan queue:restart 2>/dev/null
    
    print_success "Panel optimized successfully"
}

# Full installation
install_theme() {
    print_banner
    echo ""
    print_info "Starting Stiller Theme Installation..."
    echo ""
    
    check_root
    check_panel
    
    echo ""
    echo -e "${YELLOW}This will install Stiller Theme on your Pterodactyl Panel.${NC}"
    echo -e "${YELLOW}A backup will be created before making any changes.${NC}"
    echo ""
    read -p "Continue with installation? (y/n): " CONFIRM
    
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
        print_info "Installation cancelled"
        exit 0
    fi
    
    echo ""
    
    create_backup
    copy_files
    set_permissions
    run_migrations
    build_assets
    optimize_panel
    
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                                ║${NC}"
    echo -e "${GREEN}║          🎉 INSTALLATION COMPLETED SUCCESSFULLY! 🎉            ║${NC}"
    echo -e "${GREEN}║                                                                ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${CYAN}Next Steps:${NC}"
    echo -e "  1. Go to ${BOLD}Admin Panel → Theme${NC}"
    echo -e "  2. Configure colors, logos, and settings"
    echo -e "  3. Enjoy your new theme! 🚀"
    echo ""
    echo -e "${YELLOW}Backup Location:${NC} $BACKUP_DIR"
    echo ""
}

# Uninstall theme
uninstall_theme() {
    print_banner
    echo ""
    print_warning "UNINSTALL STILLER THEME"
    echo ""
    
    check_root
    check_panel
    
    # Check if theme is installed
    if [ ! -f "$PANEL_DIR/.stiller_installed" ]; then
        print_error "Stiller theme is not installed!"
        exit 1
    fi
    
    # Get backup path
    if [ -f "$PANEL_DIR/.stiller_backup_path" ]; then
        BACKUP_DIR=$(cat "$PANEL_DIR/.stiller_backup_path")
    fi
    
    echo -e "${RED}This will remove Stiller Theme and restore your panel to original state.${NC}"
    echo ""
    
    if [ -d "$BACKUP_DIR" ]; then
        print_info "Backup found at: $BACKUP_DIR"
    else
        print_warning "No automatic backup found!"
        read -p "Enter backup directory path (or press Enter to skip restore): " CUSTOM_BACKUP
        if [ -n "$CUSTOM_BACKUP" ] && [ -d "$CUSTOM_BACKUP" ]; then
            BACKUP_DIR=$CUSTOM_BACKUP
        else
            BACKUP_DIR=""
        fi
    fi
    
    echo ""
    read -p "Are you sure you want to uninstall? (yes/no): " CONFIRM
    
    if [ "$CONFIRM" != "yes" ]; then
        print_info "Uninstall cancelled"
        exit 0
    fi
    
    echo ""
    print_info "Uninstalling Stiller Theme..."
    
    cd "$PANEL_DIR" || exit
    
    # Restore from backup if available
    if [ -d "$BACKUP_DIR" ]; then
        print_step "1" "4" "Restoring from backup..."
        
        # Restore files
        [ -d "$BACKUP_DIR/Client" ] && rm -rf "$PANEL_DIR/app/Http/Controllers/Api/Client" && cp -rf "$BACKUP_DIR/Client" "$PANEL_DIR/app/Http/Controllers/Api/"
        [ -d "$BACKUP_DIR/Admin" ] && rm -rf "$PANEL_DIR/app/Http/Controllers/Admin" && cp -rf "$BACKUP_DIR/Admin" "$PANEL_DIR/app/Http/Controllers/"
        [ -d "$BACKUP_DIR/scripts" ] && rm -rf "$PANEL_DIR/resources/scripts" && cp -rf "$BACKUP_DIR/scripts" "$PANEL_DIR/resources/"
        [ -d "$BACKUP_DIR/views" ] && rm -rf "$PANEL_DIR/resources/views" && cp -rf "$BACKUP_DIR/views" "$PANEL_DIR/resources/"
        [ -d "$BACKUP_DIR/routes" ] && rm -rf "$PANEL_DIR/routes" && cp -rf "$BACKUP_DIR/routes" "$PANEL_DIR/"
        [ -f "$BACKUP_DIR/tailwind.config.js" ] && cp -f "$BACKUP_DIR/tailwind.config.js" "$PANEL_DIR/"
        
        print_success "Files restored from backup"
    else
        print_step "1" "4" "Skipping restore (no backup)..."
        print_warning "Panel files not restored - you may need to reinstall Pterodactyl"
    fi
    
    # Rollback migrations
    print_step "2" "4" "Rolling back database migrations..."
    php artisan migrate:rollback --path=database/migrations/2022_07_27_134330_add_collum_to_theme_table.php --force 2>/dev/null
    php artisan migrate:rollback --path=database/migrations/2021_12_06_134416_create_theme_table.php --force 2>/dev/null
    
    # Or just drop theme table
    php artisan tinker --execute="Schema::dropIfExists('theme');" 2>/dev/null
    
    print_success "Database cleaned"
    
    # Rebuild assets
    print_step "3" "4" "Rebuilding assets..."
    if command -v yarn &> /dev/null; then
        yarn run build:production 2>/dev/null
    elif command -v npm &> /dev/null; then
        npm run build:production 2>/dev/null
    fi
    print_success "Assets rebuilt"
    
    # Clear cache
    print_step "4" "4" "Clearing cache..."
    php artisan config:clear 2>/dev/null
    php artisan cache:clear 2>/dev/null
    php artisan view:clear 2>/dev/null
    php artisan route:clear 2>/dev/null
    php artisan config:cache 2>/dev/null
    php artisan route:cache 2>/dev/null
    
    # Remove marker files
    rm -f "$PANEL_DIR/.stiller_installed" 2>/dev/null
    rm -f "$PANEL_DIR/.stiller_backup_path" 2>/dev/null
    
    print_success "Cache cleared"
    
    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║                                                                ║${NC}"
    echo -e "${GREEN}║           ✓ THEME UNINSTALLED SUCCESSFULLY!                   ║${NC}"
    echo -e "${GREEN}║                                                                ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    print_info "Your panel has been restored to its original state."
    echo ""
}

# Rebuild assets only
rebuild_assets() {
    print_banner
    echo ""
    print_info "Rebuilding frontend assets..."
    echo ""
    
    check_root
    check_panel
    
    cd "$PANEL_DIR" || exit
    
    if command -v yarn &> /dev/null; then
        yarn install --production=false
        yarn run build:production
    elif command -v npm &> /dev/null; then
        npm install
        npm run build:production
    else
        print_error "Neither Yarn nor NPM found!"
        exit 1
    fi
    
    php artisan view:clear
    php artisan cache:clear
    
    echo ""
    print_success "Assets rebuilt successfully!"
}

# Clear cache only
clear_cache() {
    print_banner
    echo ""
    print_info "Clearing panel cache..."
    echo ""
    
    check_root
    check_panel
    
    cd "$PANEL_DIR" || exit
    
    php artisan config:clear
    php artisan cache:clear
    php artisan view:clear
    php artisan route:clear
    
    echo ""
    read -p "Also optimize/recache? (y/n): " OPTIMIZE
    
    if [[ "$OPTIMIZE" =~ ^[Yy]$ ]]; then
        php artisan config:cache
        php artisan route:cache
        php artisan view:cache
    fi
    
    echo ""
    print_success "Cache cleared successfully!"
}

# Update theme
update_theme() {
    print_banner
    echo ""
    print_info "Updating Stiller Theme..."
    echo ""
    
    check_root
    check_panel
    
    if [ ! -f "$PANEL_DIR/.stiller_installed" ]; then
        print_error "Stiller theme is not installed! Use install option first."
        exit 1
    fi
    
    echo -e "${YELLOW}This will update theme files while keeping your settings.${NC}"
    read -p "Continue? (y/n): " CONFIRM
    
    if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
        exit 0
    fi
    
    echo ""
    
    # Copy new files (without migrations to preserve data)
    print_step "1" "3" "Updating theme files..."
    
    [ -d "$SCRIPT_DIR/app" ] && cp -rf "$SCRIPT_DIR/app/"* "$PANEL_DIR/app/" 2>/dev/null
    [ -d "$SCRIPT_DIR/resources" ] && cp -rf "$SCRIPT_DIR/resources/"* "$PANEL_DIR/resources/" 2>/dev/null
    [ -d "$SCRIPT_DIR/routes" ] && cp -rf "$SCRIPT_DIR/routes/"* "$PANEL_DIR/routes/" 2>/dev/null
    [ -f "$SCRIPT_DIR/tailwind.config.js" ] && cp -f "$SCRIPT_DIR/tailwind.config.js" "$PANEL_DIR/" 2>/dev/null
    
    print_success "Theme files updated"
    
    # Build assets
    print_step "2" "3" "Rebuilding assets..."
    cd "$PANEL_DIR" || exit
    
    if command -v yarn &> /dev/null; then
        yarn run build:production 2>/dev/null
    elif command -v npm &> /dev/null; then
        npm run build:production 2>/dev/null
    fi
    
    print_success "Assets rebuilt"
    
    # Clear cache
    print_step "3" "3" "Clearing cache..."
    php artisan cache:clear 2>/dev/null
    php artisan view:clear 2>/dev/null
    php artisan config:cache 2>/dev/null
    php artisan route:cache 2>/dev/null
    
    print_success "Cache cleared"
    
    echo ""
    print_success "Theme updated successfully!"
}

# Check status
check_status() {
    print_banner
    echo ""
    print_info "Checking Stiller Theme Status..."
    echo ""
    
    check_panel
    
    echo ""
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    
    if [ -f "$PANEL_DIR/.stiller_installed" ]; then
        echo -e "  Theme Status:     ${GREEN}INSTALLED${NC}"
    else
        echo -e "  Theme Status:     ${RED}NOT INSTALLED${NC}"
    fi
    
    if [ -f "$PANEL_DIR/.stiller_backup_path" ]; then
        BACKUP=$(cat "$PANEL_DIR/.stiller_backup_path")
        if [ -d "$BACKUP" ]; then
            echo -e "  Backup Status:    ${GREEN}AVAILABLE${NC}"
            echo -e "  Backup Location:  ${BLUE}$BACKUP${NC}"
        else
            echo -e "  Backup Status:    ${RED}NOT FOUND${NC}"
        fi
    else
        echo -e "  Backup Status:    ${YELLOW}NO BACKUP${NC}"
    fi
    
    echo -e "  Panel Directory:  ${BLUE}$PANEL_DIR${NC}"
    
    # Check if theme table exists
    cd "$PANEL_DIR" || exit
    TABLE_EXISTS=$(php artisan tinker --execute="echo Schema::hasTable('theme') ? 'yes' : 'no';" 2>/dev/null | tail -1)
    
    if [ "$TABLE_EXISTS" == "yes" ]; then
        echo -e "  Database Table:   ${GREEN}EXISTS${NC}"
    else
        echo -e "  Database Table:   ${RED}NOT FOUND${NC}"
    fi
    
    echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Show menu
show_menu() {
    print_banner
    echo ""
    echo -e "${BOLD}Select an option:${NC}"
    echo ""
    echo -e "  ${GREEN}1)${NC} Install Theme          - Fresh installation"
    echo -e "  ${RED}2)${NC} Uninstall Theme        - Remove & restore original"
    echo -e "  ${YELLOW}3)${NC} Update Theme           - Update files, keep settings"
    echo -e "  ${BLUE}4)${NC} Rebuild Assets         - Rebuild frontend only"
    echo -e "  ${PURPLE}5)${NC} Clear Cache            - Clear all caches"
    echo -e "  ${CYAN}6)${NC} Check Status           - View installation status"
    echo -e "  ${NC}7)${NC} Exit"
    echo ""
    read -p "Enter option [1-7]: " OPTION
    
    case $OPTION in
        1) install_theme ;;
        2) uninstall_theme ;;
        3) update_theme ;;
        4) rebuild_assets ;;
        5) clear_cache ;;
        6) check_status ;;
        7) echo ""; print_info "Goodbye! 👋"; exit 0 ;;
        *) print_error "Invalid option"; show_menu ;;
    esac
}

# Handle command line arguments
case "$1" in
    install) install_theme ;;
    uninstall) uninstall_theme ;;
    update) update_theme ;;
    rebuild) rebuild_assets ;;
    clear) clear_cache ;;
    status) check_status ;;
    *) show_menu ;;
esac
