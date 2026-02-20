class PostsController < ApplicationController
  def index
    if params[:search]
      @posts = Post.basic_search(params[:search])
    else
      @posts = Post.where(domain: params[:domain])
    end
  end

  def show
    @post = Post.find_by(domain: params[:domain], slug: params[:slug])

    @related_posts = @post.tags.map { |tag| tag.posts.limit(3) }.flatten.uniq
  end
end
