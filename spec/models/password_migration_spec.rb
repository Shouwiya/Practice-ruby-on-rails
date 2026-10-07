require "rails_helper"
require Rails.root.join("db/migrate/20261006190000_restore_rails_password_digest")

RSpec.describe "Password column migration", type: :model do
  it "reversibly renames the bcrypt column without changing password verification or identity" do
    password = SecureRandom.hex(20)
    user = User.create!(username: "migration", display_name: "Migration", email: "migration@example.test", password: password)
    migration = RestoreRailsPasswordDigest.new
    migration.suppress_messages { migration.migrate(:down) }
    legacy = Class.new(ActiveRecord::Base) { self.table_name = "users" }
    old_record = legacy.find(user.id)
    expect(BCrypt::Password.new(old_record.encrypted_password) == password).to be(true)
    migration.suppress_messages { migration.migrate(:up) }
    User.reset_column_information
    restored = User.find(user.id)
    expect(restored.email).to eq(user.email)
    expect(!!restored.authenticate(password)).to be(true)
    expect(!!restored.authenticate(SecureRandom.hex(20))).to be(false)
  ensure
    User.reset_column_information
  end
end
