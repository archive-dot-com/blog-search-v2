class CreatePosts < ActiveRecord::Migration[8.0]
  def change
    create_table :posts do |t|
      t.string :title
      t.string :content
      t.string :domain
      t.string :slug
      t.timestamps
    end
  end
end
