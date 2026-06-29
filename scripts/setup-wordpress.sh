#!/bin/sh
set -eu

WP_PATH="${WP_PATH:-wordpress/public}"
WP_URL="${WP_URL:-http://localhost:8080}"
WP_TITLE="${WP_TITLE:-Adarsha School & College}"
WP_TAGLINE="${WP_TAGLINE:-Quality education, discipline, and service}"
WP_ADMIN_USER="${WP_ADMIN_USER:-admin}"
WP_ADMIN_PASSWORD="${WP_ADMIN_PASSWORD:-change-me-now}"
WP_ADMIN_EMAIL="${WP_ADMIN_EMAIL:-admin@example.com}"
WP_DB_NAME="${WP_DB_NAME:-wordpress}"
WP_DB_USER="${WP_DB_USER:-wordpress}"
WP_DB_PASSWORD="${WP_DB_PASSWORD:-wordpress}"
WP_DB_HOST="${WP_DB_HOST:-127.0.0.1}"
WP_TIMEZONE="${WP_TIMEZONE:-Asia/Dhaka}"
THEME_SOURCE="${THEME_SOURCE:-wordpress/wp-content/themes/adarsha-accessible}"

command -v wp >/dev/null 2>&1 || {
  echo "WP-CLI is required. Install it from https://wp-cli.org/." >&2
  exit 1
}

mkdir -p "${WP_PATH}"

if [ ! -f "${WP_PATH}/wp-load.php" ]; then
  wp core download --path="${WP_PATH}"
fi

if [ ! -f "${WP_PATH}/wp-config.php" ]; then
  wp config create \
    --path="${WP_PATH}" \
    --dbname="${WP_DB_NAME}" \
    --dbuser="${WP_DB_USER}" \
    --dbpass="${WP_DB_PASSWORD}" \
    --dbhost="${WP_DB_HOST}" \
    --skip-check
fi

if ! wp core is-installed --path="${WP_PATH}" >/dev/null 2>&1; then
  wp core install \
    --path="${WP_PATH}" \
    --url="${WP_URL}" \
    --title="${WP_TITLE}" \
    --admin_user="${WP_ADMIN_USER}" \
    --admin_password="${WP_ADMIN_PASSWORD}" \
    --admin_email="${WP_ADMIN_EMAIL}"
fi

wp theme install twentytwentyfour --path="${WP_PATH}" --activate
mkdir -p "${WP_PATH}/wp-content/themes/adarsha-accessible"
cp -R "${THEME_SOURCE}/." "${WP_PATH}/wp-content/themes/adarsha-accessible/"
wp theme activate adarsha-accessible --path="${WP_PATH}"

wp option update blogname "${WP_TITLE}" --path="${WP_PATH}"
wp option update blogdescription "${WP_TAGLINE}" --path="${WP_PATH}"
wp option update timezone_string "${WP_TIMEZONE}" --path="${WP_PATH}"
wp rewrite structure '/%postname%/' --path="${WP_PATH}" --hard

create_page() {
  local title="$1"
  local slug="$2"
  local content="$3"
  local id
  id="$(wp post list --path="${WP_PATH}" --post_type=page --name="${slug}" --field=ID | head -n 1)"
  if [ -z "${id}" ]; then
    wp post create --path="${WP_PATH}" --post_type=page --post_status=publish --post_title="${title}" --post_name="${slug}" --post_content="${content}" --porcelain
  else
    echo "${id}"
  fi
}

HOME_ID="$(create_page 'Home' 'home' '<!-- wp:heading --><h2>Welcome to Adarsha School & College</h2><!-- /wp:heading --><!-- wp:paragraph --><p>Find academic information, notices, downloads, compliance resources, and contact details from one accessible homepage.</p><!-- /wp:paragraph -->')"
create_page 'About Institution' 'about-institution' '<p>Institution history, mission, vision, and achievements.</p>' >/dev/null
create_page 'Administration' 'administration' '<p>Administration, governing body, and staff information.</p>' >/dev/null
create_page 'Academic Information' 'academic-information' '<p>Classes, curriculum, routines, results, and academic calendar.</p>' >/dev/null
create_page 'Notice Board' 'notice-board' '<p>Latest notices and announcements.</p>' >/dev/null
create_page 'Compliance / মাউশি Corner' 'compliance-maushi-corner' '<p>Compliance documents and মাউশি resources.</p>' >/dev/null
create_page 'Downloads' 'downloads' '<p>Forms, syllabi, prospectus, and other downloadable files.</p>' >/dev/null
create_page 'Gallery' 'gallery' '<p>Photo and video gallery.</p>' >/dev/null
create_page 'Contact' 'contact' '<p>Address, phone, email, office hours, and location map.</p>' >/dev/null
create_page 'Information Right' 'information-right' '<p>Right to information resources.</p>' >/dev/null
create_page 'Citizen’s Charter' 'citizens-charter' '<p>Citizen’s Charter information.</p>' >/dev/null
create_page 'National Integrity Strategy' 'national-integrity-strategy' '<p>National Integrity Strategy resources.</p>' >/dev/null
create_page 'GPMS' 'gpms' '<p>GPMS resources.</p>' >/dev/null
create_page 'Citizen E-Service' 'citizen-e-service' '<p>Citizen e-service links and guidance.</p>' >/dev/null
create_page 'Privacy / Policy' 'privacy-policy' '<p>Privacy policy and data handling information.</p>' >/dev/null
create_page 'Sitemap' 'sitemap' '<p>Website sitemap.</p>' >/dev/null

wp option update show_on_front page --path="${WP_PATH}"
wp option update page_on_front "${HOME_ID}" --path="${WP_PATH}"

create_menu() {
  local name="$1"
  if ! wp menu list --path="${WP_PATH}" --fields=name --format=csv | tail -n +2 | grep -Fxq "${name}"; then
    wp menu create "${name}" --path="${WP_PATH}"
  fi
}

add_menu_page() {
  local menu="$1"
  local slug="$2"
  local title="$3"
  local page_id
  page_id="$(wp post list --path="${WP_PATH}" --post_type=page --name="${slug}" --field=ID | head -n 1)"
  if ! wp menu item list "${menu}" --path="${WP_PATH}" --format=json | grep -q '"title":"'"${title}"'"'; then
    wp menu item add-post "${menu}" "${page_id}" --path="${WP_PATH}"
  fi
}

create_menu 'Main Menu'
for item in \
  'home|Home' \
  'about-institution|About Institution' \
  'administration|Administration' \
  'academic-information|Academic Information' \
  'notice-board|Notice Board' \
  'compliance-maushi-corner|Compliance / মাউশি Corner' \
  'downloads|Downloads' \
  'gallery|Gallery' \
  'contact|Contact'; do
  add_menu_page 'Main Menu' "${item%%|*}" "${item#*|}"
done
wp menu location assign 'Main Menu' primary --path="${WP_PATH}"

create_menu 'Footer Menu'
for item in \
  'information-right|Information Right' \
  'citizens-charter|Citizen’s Charter' \
  'national-integrity-strategy|National Integrity Strategy' \
  'gpms|GPMS' \
  'citizen-e-service|Citizen E-Service' \
  'privacy-policy|Privacy / Policy' \
  'sitemap|Sitemap'; do
  add_menu_page 'Footer Menu' "${item%%|*}" "${item#*|}"
done
wp menu location assign 'Footer Menu' footer --path="${WP_PATH}"

wp rewrite flush --path="${WP_PATH}"

echo "WordPress setup complete at ${WP_URL}. Verify mobile navigation below 782px viewport."
