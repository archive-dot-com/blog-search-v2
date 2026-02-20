class AddCategoryToPosts < ActiveRecord::Migration[8.0]
  def change
    add_reference :posts, :category, foreign_key: { to_table: :tags }
  end
end
