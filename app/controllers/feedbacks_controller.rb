class FeedbacksController < ApplicationController
  def index
    @feedbacks = Feedback.all.order(created_at: :desc)
  end

  def new
    @feedback = Feedback.new
  end

  def create
    @feedback = Feedback.new(feedback_params)
    @feedback.status = "submitted"

    if @feedback.save
      @feedback.categorize!
      redirect_to feedbacks_path, notice: "Feedback submitted!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @feedback = Feedback.find(params[:id])
  end

  def transition
    @feedback = Feedback.find(params[:id])
    new_status = params[:status]

    begin
      @feedback.transition_to!(new_status)
      redirect_to @feedback, notice: "Status updated to #{new_status}."
    rescue ArgumentError => e
      redirect_to @feedback, alert: e.message
    end
  end

  private

  def feedback_params
    params.require(:feedback).permit(:title, :description)
  end
end
