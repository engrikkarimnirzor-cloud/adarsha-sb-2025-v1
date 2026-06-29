# WordPress Fresh Installation Plan

This directory contains the WordPress setup assets for the institution website.

## Included setup

- Fresh WordPress provisioning through `scripts/setup-wordpress.sh`.
- Lightweight child theme: `wordpress/wp-content/themes/adarsha-accessible`.
- Parent theme: Twenty Twenty-Four, selected because it is a maintained block theme with responsive navigation and accessibility-focused defaults.
- Site title: `Adarsha School & College`.
- Tagline: `Quality education, discipline, and service`.
- Timezone: `Asia/Dhaka`.
- Permalink structure: `/%postname%/`.
- Static homepage: `Home`.
- Main menu: Home, About Institution, Administration, Academic Information, Notice Board, Compliance / মাউশি Corner, Downloads, Gallery, Contact.
- Footer menu: Information Right, Citizen’s Charter, National Integrity Strategy, GPMS, Citizen E-Service, Privacy / Policy, Sitemap.

## Local Docker setup

Start WordPress and MariaDB:

```bash
docker compose -f docker-compose.wordpress.yml up -d db wordpress
```

Run the installer and content/menu setup:

```bash
docker compose -f docker-compose.wordpress.yml run --rm cli
```

Open <http://localhost:8080> and sign in with the values configured in `docker-compose.wordpress.yml`. Change the default admin password immediately for any shared environment.

## Mobile navigation verification

The child theme keeps the Twenty Twenty-Four responsive navigation behavior and adds accessible focus styling plus touch-friendly menu spacing. Verify at widths below `782px` that:

1. The menu toggle is visible and keyboard focusable.
2. Menu links are reachable by keyboard and touch.
3. Focus states are visible on links and buttons.
4. No horizontal scrolling appears.
