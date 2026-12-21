# frozen_string_literal: true

require_relative '../../test_helper'

module TechRadar
  class SeedsTest < ActiveSupport::TestCase
    SEEDS = File.expand_path('../../../db/seeds.rb', __dir__)
    TEST_LOGINS = %w[techradar_dev techradar_sales].freeze

    fixtures :users, :roles

    def test_production_seed_creates_roles_and_technologies
      load_seeds_in('production')

      assert Role.exists?(name: 'Tech Radar Entwickler')
      assert Role.exists?(name: 'Tech Radar Sales')
      assert Technology.exists?(name: 'Ruby')
    end

    def test_production_seed_creates_no_test_users
      load_seeds_in('production')

      assert_not User.exists?(login: TEST_LOGINS)
      assert_not Project.exists?(identifier: 'tech-radar')
    end

    def test_development_seed_creates_test_users_in_tech_radar_project
      load_seeds_in('development')

      project = Project.find_by!(identifier: 'tech-radar')

      assert_equal TEST_LOGINS, project.users.where(login: TEST_LOGINS).order(:login).pluck(:login)
    end

    def test_development_seed_is_idempotent
      load_seeds_in('development')

      assert_no_difference [-> { User.count }, -> { Member.count }, -> { Project.count }, -> { Technology.count }] do
        load_seeds_in('development')
      end
    end

    def test_development_seed_does_not_log_the_password
      log = StringIO.new
      Rails.stubs(:logger).returns(ActiveSupport::Logger.new(log))

      load_seeds_in('development')

      assert_not_includes log.string, 'techradar123'
    end

    private

    def load_seeds_in(env)
      Rails.stubs(:env).returns(ActiveSupport::EnvironmentInquirer.new(env))
      load SEEDS
    end
  end
end
