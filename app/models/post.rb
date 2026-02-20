class Post < ApplicationRecord
  has_and_belongs_to_many :authors
  has_and_belongs_to_many :tags
  belongs_to :category, class_name: "Tag"

  def self.basic_search(query)
    Post.where("title ILIKE ?", "%#{query}%")
  end

  def self.search(query)
  end

  alias owners authors

  def full_text
    "#{title} #{content} #{authors.map(&:full_name).join(' ')} #{tags.map(&:title).join(' ')}"
  end

  def category_name
    Tag.find(category_id).title
  end
end
