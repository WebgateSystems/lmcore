# frozen_string_literal: true

# System roles are shared rows. Creating them inside an example races when two
# processes insert the same name, and PostgreSQL reports that race as a
# deadlock on index_roles_on_name. Inserts happen on a separate connection,
# serialized by one advisory lock, and are committed before the example continues.
module SystemRoles
  LOCK_KEY = 4_120_091

  DEFINITIONS = {
    "admin" => {
      slug: "admin",
      name: "Admin",
      name_i18n: { "en" => "Admin", "pl" => "Administrator" },
      description_i18n: { "en" => "Administrator", "pl" => "Administrator" },
      permissions: %w[manage_users manage_content manage_settings],
      priority: 90
    },
    "super-admin" => {
      slug: "super-admin",
      name: "Super Admin",
      name_i18n: { "en" => "Super Admin", "pl" => "Super Administrator" },
      description_i18n: { "en" => "Super Administrator", "pl" => "Super Administrator" },
      permissions: [ "*" ],
      priority: 100
    },
    "moderator" => {
      slug: "moderator",
      name: "Moderator",
      name_i18n: { "en" => "Moderator", "pl" => "Moderator" },
      description_i18n: { "en" => "Moderator", "pl" => "Moderator" },
      permissions: %w[moderate_comments moderate_content],
      priority: 50
    },
    "author" => {
      slug: "author",
      name: "Author",
      name_i18n: { "en" => "Author", "pl" => "Autor" },
      description_i18n: { "en" => "Author", "pl" => "Autor" },
      permissions: %w[create_content edit_own_content],
      priority: 30
    }
  }.freeze

  def self.seed!
    DEFINITIONS.each_key { |slug| ensure!(slug) }
  end

  def self.ensure!(slug)
    attrs = DEFINITIONS.fetch(slug)
    find(attrs) || insert!(attrs)
  end

  def self.find(attrs)
    Role.find_by(slug: attrs[:slug]) || Role.find_by(name: attrs[:name])
  end

  def self.insert!(attrs)
    role_id = nil
    error = nil

    Thread.new do
      ActiveRecord::Base.connection_pool.with_connection do
        ActiveRecord::Base.transaction do
          ActiveRecord::Base.connection.execute("SELECT pg_advisory_xact_lock(#{LOCK_KEY})")
          existing = find(attrs)
          if existing
            role_id = existing.id
          else
            role = Role.new(
              slug: attrs[:slug],
              name_i18n: attrs[:name_i18n],
              description_i18n: attrs[:description_i18n],
              permissions: attrs[:permissions],
              priority: attrs[:priority],
              system_role: true
            )
            role.write_attribute(:name, attrs[:name])
            role.save!
            role_id = role.id
          end
        end
      end
    rescue ActiveRecord::RecordNotUnique, ActiveRecord::Deadlocked => e
      error = e
    ensure
      ActiveRecord::Base.connection_pool.release_connection
    end.join

    return Role.find(role_id) if role_id

    found = find(attrs)
    return found if found

    raise error if error

    raise ActiveRecord::RecordNotFound, "system role #{attrs[:slug]} was not created"
  end
end
