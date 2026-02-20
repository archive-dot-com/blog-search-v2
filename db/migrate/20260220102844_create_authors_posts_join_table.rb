class CreateAuthorsPostsJoinTable < ActiveRecord::Migration[8.0]
  def change
    create_join_table :authors, :posts do |t|
      t.index :author_id
      t.index :post_id
    end
  end
end
