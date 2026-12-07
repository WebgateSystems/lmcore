# frozen_string_literal: true

log('=== Loading Firmotron blog seed ===')

pwd = 'devpass123!'
author_role = Role.find_by!(slug: 'author')
plan = PricePlan.find_by(slug: 'professional') || PricePlan.first

firmotron = User.find_by(email: 'kontakt@firmotron.pl')
unless firmotron
  firmotron = User.create!(
    email: 'kontakt@firmotron.pl',
    password: pwd,
    password_confirmation: pwd,
    username: 'firmotron',
    first_name: 'Firmotron',
    last_name: 'Sp. z o.o.',
    display_name: 'Firmotron',
    display_name_i18n: { pl: 'Firmotron' },
    bio: 'Zacznij lepiej zarządzać swoim biznesem, z jednego miejsca.',
    locale: 'pl',
    status: 'active',
    confirmed_at: Time.current,
    price_plan: plan,
    vanity_domain: 'website.firmotron.pl'
  )
  log("  [Firmotron] Created user: #{firmotron.email} (username: #{firmotron.username})")
else
  log("  [Firmotron] User already exists: #{firmotron.email} (username: #{firmotron.username})")
end

firmotron.assign_role!(author_role)

theme = Theme.find_or_create_by!(slug: 'firmotron') do |t|
  t.name = 'Firmotron'
  t.description = 'Port WordPress theme website.firmotron.pl do Liquid'
  t.author = 'LibreMedia Team'
  t.version = '1.0.0'
  t.path = 'firmotron'
  t.status = 'active'
  t.is_system = false
  t.is_premium = false
  t.config = {
    'layout' => 'corporate',
    'sidebar' => false,
    'footer' => true,
    'header_sticky' => false,
    'max_width' => '1336px'
  }
  t.color_scheme = {
    'primary' => '#c9138f',
    'secondary' => '#232323',
    'accent' => '#c9138f',
    'background' => '#ffffff',
    'surface' => '#f6f6f6',
    'text' => '#232323'
  }
end

user_theme = UserTheme.find_or_create_by!(user: firmotron, theme: theme)
user_theme.update!(active: true) unless user_theme.active?

settings = {
  'site_name' => 'Firmotron',
  'site_description' => 'Zacznij lepiej zarządzać swoim biznesem, z jednego miejsca.',
  'default_locale' => 'pl',
  'available_locales' => 'pl'
}
settings.each do |key, value|
  SiteSetting.find_or_create_by!(user: firmotron, key: key) do |setting|
    setting.value = value
    setting.category = 'general'
    setting.value_type = 'string'
  end
end

dump_path = Rails.root.join('..', 'website.firmotron.pl', 'blueform_firmotron.mysql')
importer = Wordpress::DumpPostsImportService.new(user: firmotron, dump_path: dump_path)
if dump_path.exist?
  log("  [Firmotron] Importing published posts from #{dump_path}...")
  stats = importer.call
  log("  [Firmotron] WordPress posts: seen=#{stats[:seen]} created=#{stats[:created]} skipped=#{stats[:skipped]} errors=#{stats[:errors]} media_rewritten=#{stats[:media_rewritten]}")
else
  rewritten = importer.rewrite_stored_media_urls!
  log("  [Firmotron] WordPress dump not found at #{dump_path}; rewrote media URLs on #{rewritten} existing posts")
end

log('=== Firmotron blog seed loaded ===')
