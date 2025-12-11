#!/bin/bash
# Add error-pages.conf include and location block to all nginx sites

for conf in /etc/nginx/sites-enabled/*.online /etc/nginx/sites-enabled/emby.9river.online.conf; do
    [ -f "$conf" ] || continue
    
    # Skip if already has error-pages
    if grep -q "error-pages.conf" "$conf"; then
        echo "Skipping $conf (already configured)"
        continue
    fi
    
    echo "Processing $conf"
    
    # Backup
    cp "$conf" "$conf.bak"
    
    # Add include and location block after each server { line
    awk '
    /^server \{/ {
        print
        print "    include /etc/nginx/conf.d/error-pages.conf;"
        print ""
        print "    location = /502.html {"
        print "        root /var/www/html;"
        print "        internal;"
        print "    }"
        print ""
        next
    }
    { print }
    ' "$conf.bak" > "$conf"
done

echo "Done! Testing config..."
nginx -t
