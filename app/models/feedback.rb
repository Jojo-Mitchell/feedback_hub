class Feedback < ApplicationRecord
  STATUSES = %w[declined planned shipped submitted under_review].freeze
  AI_CONFIDENCE_THRESHOLD = 0.8
  TRANSITIONS = {
    "submitted"    => %w[under_review declined],
    "under_review" => %w[planned declined],
    "planned"      => %w[shipped declined],
    "shipped"      => [],
    "declined"     => ["under_review"]
  }.freeze

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10 }
  validates :status, presence: true, inclusion: { in: STATUSES }

  def can_transition_to?(new_status)
    return false if status.nil?
    TRANSITIONS.fetch(status, []).include?(new_status)
  end

  def transition_to!(new_status)
    unless can_transition_to?(new_status)
      raise ArgumentError, "Cannot move from '#{status}' to '#{new_status}'."
    end
    update!(status: new_status)
  end

  def allowed_transitions
    TRANSITIONS.fetch(status, [])
  end

  def categorize!
    result = FeedbackCategorizer.new(title: title, description: description).call
    return if result[:error] # AI failed — leave uncategorized, don't break anything

    attrs = {
      ai_suggested_category: result[:category],
      ai_confidence: result[:confidence]
    }
    # Only auto-apply the category if the AI is confident enough
    attrs[:category] = result[:category] if result[:confidence].to_f >= AI_CONFIDENCE_THRESHOLD

    update!(attrs)
  end
end
