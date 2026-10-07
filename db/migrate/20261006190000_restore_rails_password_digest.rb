class RestoreRailsPasswordDigest < ActiveRecord::Migration[8.1]
  def change
    # Rename in place: no password reset, rehash, or user ID change.
    rename_column :users, :encrypted_password, :password_digest
  end
end
