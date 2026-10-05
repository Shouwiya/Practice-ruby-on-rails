class AddSlugsToPosts < ActiveRecord::Migration[8.1]
  def change
    add_column :posts, :slug, :string

    reversible do |direction|
      direction.up do
        posts = Class.new(ActiveRecord::Base) { self.table_name = "posts" }
        posts.reset_column_information
        posts.find_each do |post|
          base = post.title.to_s.parameterize.presence || "post"
          posts.where(id: post.id).update_all(slug: "#{base}-#{SecureRandom.hex(6)}")
        end
      end
    end

    change_column_null :posts, :slug, false
    add_index :posts, :slug, unique: true
  end
end
