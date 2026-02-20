require "ffaker"

DOMAINS = %w[
  beauty sport technology travel food health fitness finance
  science education entertainment politics gaming fashion music
  parenting photography nature architecture history business
].freeze

puts "Clearing existing data..."
ActiveRecord::Base.connection.execute("TRUNCATE authors_posts, posts_tags, posts, authors, tags RESTART IDENTITY CASCADE")

# ---------------------------------------------------------------------------
# Categories (100) — tags with is_category: true
# ---------------------------------------------------------------------------
puts "Seeding 100 categories..."
category_titles = 100.times.map { FFaker::Book.genre }.uniq
category_titles = category_titles + 100.times.map { FFaker::InternetSE.domain_word } until category_titles.size >= 100
category_titles = category_titles.first(100).map(&:capitalize).uniq.first(100)

categories = category_titles.map { |title| { title: title, is_category: true, created_at: Time.current, updated_at: Time.current } }
Tag.insert_all(categories)
category_ids = Tag.where(is_category: true).pluck(:id)

# ---------------------------------------------------------------------------
# Tags (10k) — regular tags
# ---------------------------------------------------------------------------
puts "Seeding 10k tags..."
tag_rows = 10_000.times.map do
  { title: FFaker::HipsterIpsum.word, is_category: false, created_at: Time.current, updated_at: Time.current }
end
Tag.insert_all(tag_rows)
tag_ids = Tag.where(is_category: false).pluck(:id)

# ---------------------------------------------------------------------------
# Authors (10k)
# ---------------------------------------------------------------------------
puts "Seeding 10k authors..."
author_rows = 10_000.times.map do
  { full_name: FFaker::Name.name, created_at: Time.current, updated_at: Time.current }
end
Author.insert_all(author_rows)
author_ids = Author.pluck(:id)

# ---------------------------------------------------------------------------
# Posts (10k)
# ---------------------------------------------------------------------------
puts "Seeding 10k posts..."
post_rows = 10_000.times.map do
  domain = DOMAINS.sample
  title  = FFaker::Book.title
  slug   = "#{title.downcase.gsub(/[^a-z0-9]+/, '-').gsub(/^-|-$/, '')}-#{SecureRandom.hex(4)}"
  {
    title:       title,
    content:     FFaker::HipsterIpsum.paragraphs(4).join("\n\n"),
    domain:      domain,
    slug:        slug,
    category_id: category_ids.sample,
    created_at:  Time.current,
    updated_at:  Time.current
  }
end
Post.insert_all(post_rows)
post_ids = Post.pluck(:id)

# ---------------------------------------------------------------------------
# authors_posts join — each post gets 5..50 authors
# ---------------------------------------------------------------------------
puts "Seeding authors_posts join table..."
authors_posts_rows = []
post_ids.each do |post_id|
  author_count = rand(5..50)
  author_ids.sample(author_count).each do |author_id|
    authors_posts_rows << { post_id: post_id, author_id: author_id }
  end
end
# insert_all in batches to avoid huge single query
authors_posts_rows.each_slice(5_000) do |batch|
  ActiveRecord::Base.connection.execute(
    "INSERT INTO authors_posts (post_id, author_id) VALUES #{batch.map { |r| "(#{r[:post_id]}, #{r[:author_id]})" }.join(', ')} ON CONFLICT DO NOTHING"
  )
end

# ---------------------------------------------------------------------------
# posts_tags join — each post gets 1..10 tags
# ---------------------------------------------------------------------------
puts "Seeding posts_tags join table..."
posts_tags_rows = []
post_ids.each do |post_id|
  tag_ids.sample(rand(1..10)).each do |tag_id|
    posts_tags_rows << { post_id: post_id, tag_id: tag_id }
  end
end
posts_tags_rows.each_slice(5_000) do |batch|
  ActiveRecord::Base.connection.execute(
    "INSERT INTO posts_tags (post_id, tag_id) VALUES #{batch.map { |r| "(#{r[:post_id]}, #{r[:tag_id]})" }.join(', ')} ON CONFLICT DO NOTHING"
  )
end

puts "Done!"
puts "  Posts:      #{Post.count}"
puts "  Authors:    #{Author.count}"
puts "  Tags:       #{Tag.where(is_category: false).count}"
puts "  Categories: #{Tag.where(is_category: true).count}"
