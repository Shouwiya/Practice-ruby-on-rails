# Run before development migration: ruby bin/rails runner -e test script/verify_legacy_password.rb
abort "TEST environment required" unless Rails.env.test?
require "securerandom"
require_relative "../db/migrate/20261006090000_migrate_users_to_devise"

# A real disposable row, using the old password implementation. Roll back all
# schema/data changes afterwards. Never log SQL bindings or credential values.
ActiveRecord::Base.logger = nil
ActiveRecord::Migration.verbose = false
class LegacyPasswordUser < ActiveRecord::Base
  self.table_name = "users"
  has_secure_password
end
class DevisePasswordUser < ActiveRecord::Base
  self.table_name = "users"
  devise :database_authenticatable
end

ActiveRecord::Base.transaction do
  migration = MigrateUsersToDevise.new
  migration.migrate(:down) if ActiveRecord::Base.connection.column_exists?(:users, :encrypted_password)
  LegacyPasswordUser.reset_column_information
  password = SecureRandom.hex(20)
  legacy = LegacyPasswordUser.create!(email_address: "compatibility@example.test", username: "compatibility", display_name: "Compatibility", password: password)
  id = legacy.id
  migration.migrate(:up)
  DevisePasswordUser.reset_column_information
  migrated = DevisePasswordUser.find(id)
  abort "FAIL: legacy password was not accepted" unless migrated.valid_password?(password)
  abort "FAIL: wrong password accepted" if migrated.valid_password?(SecureRandom.hex(20))
  abort "FAIL: user identity changed" unless migrated.email == "compatibility@example.test" && migrated.username == "compatibility"
  abort "FAIL: email unique index missing" unless ActiveRecord::Base.connection.index_exists?(:users, :email, unique: true)
  migration.migrate(:down)
  LegacyPasswordUser.reset_column_information
  abort "FAIL: rollback password check failed" unless LegacyPasswordUser.find(id).authenticate(password)
  puts "PASS: legacy bcrypt accepted by Devise; wrong password rejected; identity/index preserved; rollback verified (test only)."
  raise ActiveRecord::Rollback
end
