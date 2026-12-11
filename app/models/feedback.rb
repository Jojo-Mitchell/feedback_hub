class Feedback < ApplicationRecord
  STATUSES = %w[declined planned shipped submitted under_review].freeze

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
end
