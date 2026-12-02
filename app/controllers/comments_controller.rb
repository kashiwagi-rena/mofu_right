class CommentsController < ApplicationController
  before_action :authenticate_user!

  def create
    comment = current_user.comments.build(comment_params)
    if comment.save
      flash[:alert] = t('defaults.message.created')
      redirect_to post_path(comment.post)
    else
      flash[:alert] = t('defaults.message.not_created')
      redirect_to post_path(comment.post)
    end
  end

  private

  def comment_params
    params.require(:comment).permit(:body).merge(post_id: params[:post_id])
  end
end
