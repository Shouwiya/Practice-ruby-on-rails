class CreateSocialFeatures < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :username, :string, null: false
    add_column :users, :display_name, :string, null: false
    add_column :users, :bio, :text
    add_column :users, :role, :integer, default: 0, null: false
    add_index :users, :username, unique: true

    create_table :posts do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :caption, null: false
      t.string :location
      t.string :topic, null: false, default: "Everyday"
      t.string :demo_image
      t.boolean :hidden, null: false, default: false
      t.timestamps
    end
    add_index :posts, [:hidden, :created_at]

    create_table :comments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.text :body, null: false
      t.timestamps
    end

    create_table :likes do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.timestamps
    end
    add_index :likes, [:user_id, :post_id], unique: true

    create_table :bookmarks do |t|
      t.references :user, null: false, foreign_key: true
      t.references :post, null: false, foreign_key: true
      t.timestamps
    end
    add_index :bookmarks, [:user_id, :post_id], unique: true

    create_table :follows do |t|
      t.references :follower, null: false, foreign_key: { to_table: :users }
      t.references :followed, null: false, foreign_key: { to_table: :users }
      t.timestamps
    end
    add_index :follows, [:follower_id, :followed_id], unique: true
  end
end

