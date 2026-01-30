# Stiller Theme for Pterodactyl Panel

![Pterodactyl](https://img.shields.io/badge/Pterodactyl-v1.12.0-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## 📋 Requirements

- Pterodactyl Panel v1.12.0
- PHP 8.0+
- Node.js 16+ & Yarn/NPM
- MySQL/MariaDB

## 🚀 Quick Installation (Linux)

### Option 1: Auto Installer (Recommended)

```bash
# Navigate to theme folder
cd /path/to/stiller-theme

# Make installer executable
chmod +x install.sh

# Run installer
sudo ./install.sh
```

### Option 2: Manual Installation

```bash
# 1. Create backup
cd /var/www/pterodactyl
cp -r app/Http/Controllers/Api/Client backup_client
cp -r resources backup_resources
cp -r routes backup_routes

# 2. Copy theme files
cp -r /path/to/stiller/app/* /var/www/pterodactyl/app/
cp -r /path/to/stiller/resources/* /var/www/pterodactyl/resources/
cp -r /path/to/stiller/routes/* /var/www/pterodactyl/routes/
cp -r /path/to/stiller/database/* /var/www/pterodactyl/database/
cp /path/to/stiller/tailwind.config.js /var/www/pterodactyl/

# 3. Run migrations
cd /var/www/pterodactyl
php artisan migrate

# 4. Set permissions
chown -R www-data:www-data /var/www/pterodactyl/*

# 5. Build assets
yarn install
yarn run build:production

# 6. Clear cache
php artisan config:clear
php artisan cache:clear
php artisan view:clear

# 7. Optimize (optional)
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

## 🎨 Theme Features

- ✅ **Full Color Customization** - Customize all colors from admin panel
- ✅ **Dark/Light Mode** - Toggle between dark and light themes
- ✅ **Custom Logo** - Set your own logo and favicon
- ✅ **Background Image** - Add custom background image
- ✅ **Meta Settings** - Customize meta tags for SEO
- ✅ **Alert System** - Display info/warning/error/success alerts
- ✅ **Social Links** - Add Discord, Website, Billing, Status page links
- ✅ **Server List Styles** - Choose between Table and Cards view
- ✅ **Element Manager** - Enable/disable sidebar elements
- ✅ **Button Customization** - Customize button colors and border radius

## ⚙️ Configuration

After installation, go to:

**Admin Panel → Theme**

You'll find these tabs:
1. **General Settings** - Logo, background image
2. **Color Settings** - All color customizations
3. **Meta Settings** - Title, description, meta color
4. **Buttons & Input** - Button colors, border radius
5. **Elements Manager** - Toggle UI elements
6. **Alert Manager** - Configure alerts
7. **Social Manager** - Add social links

## 📁 File Structure

```
stiller/
├── app/
│   ├── Http/
│   │   └── Controllers/
│   │       ├── Admin/
│   │       │   └── Theme/          # Admin theme controllers
│   │       └── Api/
│   │           └── Client/         # API controller for theme data
│   └── Transformers/
├── database/
│   └── migrations/                 # Theme database migrations
├── resources/
│   ├── scripts/
│   │   ├── api/                    # API calls
│   │   ├── assets/css/             # Global styles
│   │   └── components/             # React components
│   └── views/
│       └── admin/
│           └── theme/              # Admin blade views
├── routes/
│   ├── admin.php                   # Admin routes
│   └── api-client.php              # API routes
├── tailwind.config.js              # Tailwind configuration
└── install.sh                      # Auto installer
```

## 🔧 Troubleshooting

### Assets not loading
```bash
cd /var/www/pterodactyl
yarn run build:production
```

### Theme colors not applying
```bash
php artisan cache:clear
php artisan config:clear
php artisan view:clear
```

### Migration errors
```bash
php artisan migrate:status
php artisan migrate --force
```

### Permission issues
```bash
chown -R www-data:www-data /var/www/pterodactyl
chmod -R 755 /var/www/pterodactyl/storage
chmod -R 755 /var/www/pterodactyl/bootstrap/cache
```

## 🔄 Updating

1. Create backup first
2. Download new theme version
3. Run installer again with option 1
4. Rebuild assets

## 🗑️ Uninstalling

Run the installer and select option 2 (Uninstall):
```bash
sudo ./install.sh
# Select option 2
```

Or manually restore from backup:
```bash
cp -r /path/to/backup/* /var/www/pterodactyl/
php artisan migrate:rollback
```

## ⚠️ Important Notes

- Always create a backup before installation
- This theme is compatible with Pterodactyl v1.12.0
- For other versions, compatibility may vary
- After any update, rebuild assets with `yarn run build:production`

## 📝 Support

If you encounter issues:
1. Check the troubleshooting section
2. Ensure all requirements are met
3. Verify file permissions
4. Check Laravel logs at `storage/logs/laravel.log`

## 📄 License

This theme is licensed under the MIT License.

---

**Enjoy your new Pterodactyl theme! 🎉**
