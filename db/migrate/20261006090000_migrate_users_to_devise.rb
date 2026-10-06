class MigrateUsersToDevise < ActiveRecord::Migration[8.1]
  def change
    # Rename in place: preserve user IDs, email values and existing bcrypt hashes.
    rename_column :users, :email_address, :email
    rename_column :users, :password_digest, :encrypted_password
    add_column :users, :reset_password_token, :string
    add_column :users, :reset_password_sent_at, :datetime
    add_column :users, :remember_created_at, :datetime
    add_index :users, :reset_password_token, unique: true
  end
end
