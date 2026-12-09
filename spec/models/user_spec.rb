# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User do
  describe 'validations' do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_uniqueness_of(:email).case_insensitive }
    it { is_expected.to validate_uniqueness_of(:username).case_insensitive.allow_nil }
    it { is_expected.to validate_uniqueness_of(:phone).allow_nil }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending active suspended deleted]) }

    it 'validates email format' do
      user = build(:user, email: 'invalid')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it 'validates username format' do
      user = build(:user, username: 'invalid user!')
      expect(user).not_to be_valid
      expect(user.errors[:username]).to be_present
    end

    it 'validates username length' do
      user = build(:user, username: 'a')
      expect(user).not_to be_valid
    end
  end

  describe 'associations' do
    it { is_expected.to belong_to(:price_plan).optional }
    it { is_expected.to have_many(:role_assignments).dependent(:destroy) }
    it { is_expected.to have_many(:assigned_roles).through(:role_assignments) }
    it { is_expected.to have_many(:posts).dependent(:destroy) }
    it { is_expected.to have_many(:videos).dependent(:destroy) }
    it { is_expected.to have_many(:photos).dependent(:destroy) }
    it { is_expected.to have_many(:pages).dependent(:destroy) }
    it { is_expected.to have_many(:comments).dependent(:nullify) }
    it { is_expected.to have_many(:reactions).dependent(:destroy) }
    it { is_expected.to have_many(:notifications).dependent(:destroy) }
    it { is_expected.to have_many(:subscriptions).dependent(:destroy) }
    it { is_expected.to have_many(:following) }
    it { is_expected.to have_many(:followers) }
  end

  describe 'callbacks' do
    it 'normalizes email before save' do
      user = create(:user, email: '  USER@EXAMPLE.COM  ')
      expect(user.email).to eq('user@example.com')
    end

    it 'normalizes blank vanity domain to nil' do
      user = build(:user, vanity_domain: '')
      user.valid?
      expect(user.vanity_domain).to be_nil
    end

    it 'normalizes vanity domain casing and whitespace' do
      user = build(:user, vanity_domain: '  Example.COM  ')
      user.valid?
      expect(user.vanity_domain).to eq('example.com')
    end

    it 'sets defaults on create' do
      user = User.new(email: 'test@example.com', password: 'password123')
      user.valid?
      expect(user.status).to eq('pending')
      expect(user.locale).to eq(I18n.default_locale.to_s)
      expect(user.timezone).to eq('UTC')
    end
  end

  describe 'status management' do
    let(:user) { create(:user, status: 'pending') }

    it 'activates user' do
      user.activate!
      expect(user.status).to eq('active')
    end

    it 'suspends user' do
      user.suspend!
      expect(user.status).to eq('suspended')
    end

    it 'soft deletes user' do
      user.soft_delete!
      expect(user.status).to eq('deleted')
      expect(user.discarded?).to be true
    end
  end

  describe 'role helpers' do
    it 'identifies super admin' do
      user = create(:user, :super_admin)
      expect(user.super_admin?).to be true
      expect(user.admin?).to be true
    end

    it 'identifies admin' do
      user = create(:user, :admin)
      expect(user.super_admin?).to be false
      expect(user.admin?).to be true
    end

    it 'identifies author' do
      user = create(:user, :author)
      expect(user.author?).to be true
    end
  end

  describe '#full_name' do
    it 'returns first and last name' do
      user = build(:user, first_name: 'John', last_name: 'Doe')
      expect(user.full_name).to eq('John Doe')
    end

    it 'falls back to display_name' do
      user = build(:user, first_name: nil, last_name: nil, display_name: 'Johnny')
      expect(user.full_name).to eq('Johnny')
    end

    it 'falls back to username' do
      user = build(:user, first_name: nil, last_name: nil, display_name: nil, username: 'johnny')
      expect(user.full_name).to eq('johnny')
    end

    it 'falls back to email prefix' do
      user = build(:user, first_name: nil, last_name: nil, display_name: nil, username: nil, email: 'john@example.com')
      expect(user.full_name).to eq('john')
    end
  end

  describe 'following' do
    let(:user) { create(:user) }
    let(:other_user) { create(:user) }

    it 'follows another user' do
      user.follow(other_user)
      expect(user.following?(other_user)).to be true
      expect(other_user.followed_by?(user)).to be true
    end

    it 'unfollows a user' do
      user.follow(other_user)
      user.unfollow(other_user)
      expect(user.following?(other_user)).to be false
    end

    it 'does not create duplicate follows' do
      user.follow(other_user)
      expect { user.follow(other_user) }.not_to change { Follow.count }
    end
  end

  describe 'subscription helpers' do
    it 'checks if user can create post' do
      plan = create(:price_plan, posts_limit: 30, disk_space_mb: 100)
      user = create(:user, price_plan: plan)
      expect(user.can_create_post?).to be true
    end

    it 'prevents post creation when limit reached' do
      plan = create(:price_plan, posts_limit: 30, disk_space_mb: 100)
      user = create(:user, price_plan: plan, posts_this_month: 30)
      expect(user.can_create_post?).to be false
    end

    it 'calculates available disk space' do
      plan = create(:price_plan, posts_limit: 30, disk_space_mb: 100)
      user = create(:user, price_plan: plan, disk_space_used_bytes: 50 * 1024 * 1024)
      expect(user.disk_space_available).to eq(50 * 1024 * 1024)
    end

    it 'detects disk space exceeded' do
      plan = create(:price_plan, posts_limit: 30, disk_space_mb: 100)
      user = create(:user, price_plan: plan, disk_space_used_bytes: 150 * 1024 * 1024)
      expect(user.disk_space_exceeded?).to be true
    end

    it 'treats a missing posts limit as unlimited and a missing plan as no disk space' do
      plan = create(:price_plan, posts_limit: nil, disk_space_mb: 0)
      user = create(:user, price_plan: plan, posts_this_month: 10_000, disk_space_used_bytes: 1)
      expect(user.can_create_post?).to be true
      expect(user.disk_space_exceeded?).to be true
      expect(user.has_feature?(:chat_access)).to be false
    end

    it 'reads the current subscription and its expiry' do
      user = create(:user)
      subscription = create(:subscription, user: user, status: 'active', expires_at: 2.days.from_now)
      user.update!(subscription_expires_at: 2.days.from_now)

      expect(user.current_subscription).to eq(subscription)
      expect(user.subscription_active?).to be true
      expect(build(:user, subscription_expires_at: nil).subscription_active?).to be false
    end

    it 'exposes a plan feature' do
      plan = create(:price_plan, features: { 'chat_access' => true })
      user = create(:user, price_plan: plan)
      expect(user.has_feature?(:chat_access)).to be true
    end
  end

  describe 'names and status' do
    it 'builds initials and a localized display name' do
      user = build(
        :user,
        first_name: 'Jan',
        last_name: 'Kowalski',
        locale: 'pl',
        display_name_i18n: { 'uk' => 'Іван', 'en' => 'Jan K.' }
      )

      expect(user.initials).to eq('JK')
      expect(user.localized_display_name(locale: :uk)).to eq('Іван')
      expect(user.localized_display_name(locale: :de)).to eq('Jan K.')
      expect(user.full_name(locale: :uk)).to eq('Іван')
    end

    it 'reports active dashboard users and moderators' do
      active = create(:user, status: 'active')
      pending = create(:user, status: 'pending')
      moderator = create(:user, :moderator, status: 'active')

      expect(active).to be_active
      expect(active).to be_dashboard_user
      expect(pending).not_to be_dashboard_user
      expect(moderator).to be_moderator
      expect(active).not_to be_moderator
    end
  end

  describe 'role assignment' do
    let(:owner) { create(:user) }
    let(:member) { create(:user) }

    it 'assigns, finds, and removes global and blog roles' do
      admin_role = SystemRoles.ensure!('admin')
      editor = create(:role, slug: 'editor', role_name: 'Editor', priority: 60, permissions: %w[edit_content])
      contributor = create(:role, slug: 'contributor', role_name: 'Contributor', priority: 40, permissions: %w[moderate_comments])
      chief = create(:role, slug: 'chief', role_name: 'Chief', priority: 75, permissions: %w[manage_content])
      unused = create(:role, slug: 'unassigned', role_name: 'Unassigned', priority: 1)

      member.assign_role!('admin', granted_by: owner, expires_at: 1.day.from_now)
      expect(member.global_roles).to include(admin_role)
      expect(member.highest_role.slug).to eq('admin')
      expect(member.has_any_role?).to be true
      expect(member.has_permission?('manage_users')).to be true
      expect(member.has_permission_for_blog?('manage_users', owner)).to be true
      member.remove_role!('admin')

      member.assign_role!(contributor, scope: owner)
      expect(member.can_moderate?(owner)).to be true
      member.remove_role!(contributor, scope: owner)

      member.assign_role!(editor, scope: owner)
      expect(member.can_moderate?(owner)).to be false
      expect(member.can_edit?(owner)).to be true
      member.remove_role!(editor, scope: owner)

      member.assign_role!(chief, scope: owner)
      expect(member.roles_for_blog(owner).map(&:slug)).to eq([ 'chief' ])
      expect(member.highest_role(scope: owner).slug).to eq('chief')
      expect(member.has_role?('chief', scope: owner)).to be true
      expect(member.has_role_with_priority?(70, scope: owner)).to be true
      expect(member.can_moderate?(owner)).to be true
      expect(member.can_author?(owner)).to be true
      expect(owner.blog_collaborators).to include(member)
      expect { member.remove_role!(unused, scope: owner) }.not_to raise_error
    end

    it 'lets a plain author publish on a blog without moderating it' do
      author_role = SystemRoles.ensure!('author')
      member.assign_role!(author_role, scope: owner)

      expect(member.can_moderate?(owner)).to be false
      expect(member.can_edit?(owner)).to be false
      expect(member.can_author?(owner)).to be true
      expect(member.has_permission?('manage_users')).to be false
      expect(member.has_permission_for_blog?('create_content', owner)).to be true
      expect(member.has_permission_for_blog?('missing', owner)).to be false
    end

    it 'ignores expired blog assignments when listing collaborators' do
      role = create(:role, slug: 'guest-editor', role_name: 'Guest Editor', priority: 55)
      member.assign_role!(role, scope: owner, expires_at: 1.day.ago)

      expect(owner.blog_collaborators).not_to include(member)
    end
  end
end
