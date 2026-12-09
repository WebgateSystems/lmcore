# frozen_string_literal: true

log('=== Loading Jerzy Sładkowski blog seed ===')

pwd = 'devpass123!'
author_role = Role.find_by!(slug: 'author')
plan = PricePlan.find_by(slug: 'professional') || PricePlan.first

sladkowski = User.find_by(email: 'jerzy@sladkowski.uk') || User.find_by(username: 'js')
unless sladkowski
  sladkowski = User.create!(
    email: 'jerzy@sladkowski.uk',
    password: pwd,
    password_confirmation: pwd,
    username: 'js',
    first_name: 'Jerzy',
    last_name: 'Sładkowski',
    display_name: 'Jerzy Sładkowski',
    display_name_i18n: { pl: 'Jerzy Sładkowski', en: 'Jerzy Sladkowski' },
    bio: 'Technolog IT i publicysta.',
    locale: 'pl',
    status: 'active',
    confirmed_at: Time.current,
    price_plan: plan,
    vanity_domain: 'sladkowski.uk'
  )
  log("  [JS] Created user: #{sladkowski.email} (username: #{sladkowski.username})")
else
  log("  [JS] User already exists: #{sladkowski.email} (username: #{sladkowski.username})")
end

sladkowski.assign_role!(author_role)

theme = Theme.find_or_create_by!(slug: 'js') do |record|
  record.name = 'JS'
  record.description = 'Motyw Jerzego Sładkowskiego'
  record.author = 'LibreMedia Team'
  record.version = '1.0.0'
  record.path = 'js'
  record.status = 'active'
  record.is_system = false
  record.is_premium = false
end
theme.update!(path: 'js', status: 'active') unless theme.path == 'js' && theme.active?

user_theme = UserTheme.find_or_create_by!(user: sladkowski, theme: theme)
user_theme.update!(active: true) unless user_theme.active?

settings = {
  'site_name' => { 'pl' => 'Jerzy Sładkowski', 'en' => 'Jerzy Sladkowski', 'ru' => 'Ежи Сладковски', 'uk' => 'Єжи Сладковськи' },
  'site_description' => { 'pl' => 'Technolog IT i publicysta. Po stronie obywatela, nie algorytmów.' },
  'default_locale' => 'pl',
  'available_locales' => %w[en pl ru uk],
  'youtube_url' => 'https://www.youtube.com/@Jerzy_Sladkowski'
}
settings.each do |key, value|
  SiteSetting.set(key, value, user: sladkowski, category: 'general')
end

log('=== Jerzy Sładkowski blog seed loaded ===')
