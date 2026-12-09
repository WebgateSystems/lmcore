# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Admin::Themes", type: :request do
  let(:admin_user) { create(:user, :admin) }
  let(:regular_user) { create(:user) }
  let!(:theme) { create(:theme, name: "Default", slug: "default", path: "default", status: "default", is_system: true) }

  describe "GET /admin/themes" do
    it "returns success for admins" do
      sign_in admin_user

      get admin_themes_path

      expect(response).to have_http_status(:success)
      expect(response.body).to include("Themes")
      expect(response.body).to include("Default")
    end

    it "redirects regular users" do
      sign_in regular_user

      get admin_themes_path

      expect(response).to redirect_to(root_path)
    end
  end

  describe "POST /admin/themes" do
    before { sign_in admin_user }

    it "creates a theme record pointing at an existing folder" do
      post admin_themes_path, params: {
        theme: {
          name: "Editorial",
          slug: "editorial",
          path: "default",
          status: "active",
          version: "1.0.0",
          author: "LibreMedia",
          is_system: "1",
          is_premium: "0",
          price_cents: "0"
        }
      }

      expect(response).to redirect_to(admin_theme_path(Theme.find_by!(slug: "editorial")))
    end

    it "stores exclusive user access" do
      owner = create(:user, username: "am")

      post admin_themes_path, params: {
        theme: {
          name: "AM",
          slug: "am",
          path: "am",
          status: "active",
          version: "1.0.0",
          exclusive_user_ids: [ owner.id ]
        }
      }

      created = Theme.find_by!(slug: "am")
      expect(created.exclusive_users).to contain_exactly(owner)
    end

    it "keeps only one default theme" do
      post admin_themes_path, params: {
        theme: {
          name: "New Default",
          slug: "new-default",
          path: "default",
          status: "default",
          version: "1.0.0"
        }
      }

      created = Theme.find_by!(slug: "new-default")
      expect(created.reload.status).to eq("default")
      expect(theme.reload.status).to eq("active")
    end
  end

  describe "PATCH /admin/themes/:id" do
    before { sign_in admin_user }

    it "updates theme metadata and exclusive access" do
      owner = create(:user, username: "am")

      patch admin_theme_path(theme), params: {
        theme: {
          name: "Default Updated",
          slug: theme.slug,
          path: "default",
          status: "default",
          version: "1.0.1",
          exclusive_user_ids: [ owner.id ]
        }
      }

      expect(response).to redirect_to(admin_theme_path(theme))
      expect(theme.reload.name).to eq("Default Updated")
      expect(theme.exclusive_users).to contain_exactly(owner)
    end

    it "renders the edit form again when the theme is invalid" do
      patch admin_theme_path(theme), params: { theme: { name: theme.name, slug: theme.slug, version: "nope" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(theme.reload.version).to eq("1.0.0")
    end
  end

  describe "GET show, new, and edit" do
    before { sign_in admin_user }

    it "renders a theme, the new form, and the edit form" do
      get admin_theme_path(theme)
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Default")

      get new_admin_theme_path
      expect(response).to have_http_status(:success)

      get edit_admin_theme_path(theme)
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /admin/themes filters" do
    before { sign_in admin_user }

    it "filters by status and a search query" do
      create(:theme, name: "Inactive One", slug: "inactive-one", status: "inactive")

      get admin_themes_path, params: { status: "default", q: "Def" }
      expect(response.body).to include("Default")
      expect(response.body).not_to include("Inactive One")
    end
  end

  describe "DELETE /admin/themes/:id" do
    before { sign_in admin_user }

    it "deletes the theme" do
      extra = create(:theme, name: "Disposable", slug: "disposable")

      expect {
        delete admin_theme_path(extra)
      }.to change(Theme, :count).by(-1)

      expect(response).to redirect_to(admin_themes_path)
    end
  end

  describe "theme archives" do
    before { sign_in admin_user }

    def uploaded_archive
      file = Tempfile.new([ "theme", ".zip" ])
      file.write("zip")
      file.flush
      Rack::Test::UploadedFile.new(file.path, "application/zip")
    ensure
      file&.close
    end

    def stub_archive_entries(names)
      zip = instance_double(Zip::File)
      allow(Zip::File).to receive(:open).and_yield(zip)
      entries = names.map do |name|
        entry = instance_double(Zip::Entry, name: name)
        allow(entry).to receive(:extract) do |target, &block|
          block&.call
          FileUtils.mkdir_p(File.dirname(target))
          File.write(target, "ok")
        end
        entry
      end
      allow(zip).to receive(:each) { |&block| entries.each { |entry| block.call(entry) } }
    end

    it "extracts a valid archive and ignores directory and dotfile entries" do
      folder = "spec-theme-archive"
      upload = uploaded_archive
      stub_archive_entries([
        "bundled/index.liquid",
        "bundled/layouts/application.liquid",
        "bundled/partials/",
        ".hidden"
      ])

      post admin_themes_path, params: {
        theme: {
          name: "Archived",
          slug: "archived-theme",
          path: folder,
          status: "active",
          version: "1.0.0",
          archive: upload
        }
      }

      created = Theme.find_by!(slug: "archived-theme")
      destination = Rails.root.join("themes", folder)
      expect(response).to redirect_to(admin_theme_path(created))
      expect(destination.join("index.liquid")).to exist
      expect(destination.join("layouts/application.liquid")).to exist
      expect(destination.join(".hidden")).not_to exist
    ensure
      FileUtils.rm_rf(Rails.root.join("themes", "spec-theme-archive"))
    end

    it "rejects an archive that would write outside the theme folder" do
      upload = uploaded_archive
      stub_archive_entries([ "../secret.txt" ])

      post admin_themes_path, params: {
        theme: {
          name: "Unsafe",
          slug: "unsafe-theme",
          path: "spec-unsafe",
          status: "active",
          version: "1.0.0",
          archive: upload
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(Theme.find_by(slug: "unsafe-theme")).to be_nil
    ensure
      FileUtils.rm_rf(Rails.root.join("themes", "spec-unsafe"))
    end

    it "rejects an archive that is not a theme" do
      upload = uploaded_archive
      stub_archive_entries([ "readme.txt" ])

      post admin_themes_path, params: {
        theme: {
          name: "Empty Archive",
          slug: "empty-archive",
          path: "spec-empty-archive",
          status: "active",
          version: "1.0.0",
          archive: upload
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("index.liquid")
    ensure
      FileUtils.rm_rf(Rails.root.join("themes", "spec-empty-archive"))
    end

    it "rejects an archive whose folder name is blank" do
      upload = uploaded_archive

      post admin_themes_path, params: {
        theme: {
          name: "Blank Path",
          slug: "blank-path",
          path: "@@@",
          status: "active",
          version: "1.0.0",
          archive: upload
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Theme folder path is required")
    end

    it "rejects a theme without a name" do
      post admin_themes_path, params: { theme: { name: "", slug: "", status: "active", version: "1.0.0" } }

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end
