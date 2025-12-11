# 502 Bad Gateway Page Deployment

## Files Created
- `502.html` - Custom 502 error page with 9R NineRiver branding
- `error-pages.conf` - Nginx config snippet for error handling

## Deployment Steps

### 1. Copy the 502 page to your webroot on the VM:
```bash
scp -i ~/.ssh/id_rsa_cloud cloud/config/nginx/502.html root@45.77.77.77:/var/www/html/502.html
```

### 2. Update your ai.9river.online nginx config:

SSH into the VM:
```bash
ssh -i ~/.ssh/id_rsa_cloud root@45.77.77.77
```

Edit `/etc/nginx/conf.d/ai.9river.online.conf` and add the error handling block inside each `server` block (both HTTP and HTTPS):

**For the HTTP server block (port 80):**
```nginx
server {
    listen 80;
    listen [::]:80;
    server_name ai.9river.online;

    proxy_intercept_errors on;
    error_page 502 /502.html;

    location = /502.html {
        root /var/www/html;
        internal;
    }

    location / {
        proxy_pass http://localhost:8080;
        # ... rest of your config
    }
    
    return 301 https://$host$request_uri;
}
```

**For the HTTPS server block (port 443):**
```nginx
server {
    listen 443 ssl;
    listen [::]:443 ssl;
    server_name ai.9river.online;

    ssl_certificate /etc/nginx/ssl/ai.9river.online.crt;
    ssl_certificate_key /etc/nginx/ssl/ai.9river.online.key;

    proxy_intercept_errors on;
    error_page 502 /502.html;

    location = /502.html {
        root /var/www/html;
        internal;
    }

    location / {
        proxy_pass http://localhost:8080;
        # ... rest of your config
    }
}
```

### 3. Test and reload nginx:

```bash
nginx -t
systemctl reload nginx
```

### 4. Test the 502 page:

You can temporarily stop the backend service to trigger a 502:
```bash
# Stop the service on port 8080, then visit https://ai.9river.online
# You should see your custom 502 page
```

## Optional: Apply to other sites

You can also include the `error-pages.conf` snippet in other site configs by adding:
```nginx
include /etc/nginx/conf.d/error-pages.conf;
```

This will reuse the same custom error page across multiple sites.
