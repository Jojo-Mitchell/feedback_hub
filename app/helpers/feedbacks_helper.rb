module FeedbacksHelper
  STATUS_COLORS = {
    "submitted"    => "#6c757d",
    "under_review" => "#0d6efd",
    "planned"      => "#6f42c1",
    "shipped"      => "#198754",
    "declined"     => "#dc3545"
  }.freeze

  def status_badge(status)
    color = STATUS_COLORS.fetch(status, "#6c757d")
    content_tag(:span, status.humanize,
                style: "background-color: #{color}; color: white; padding: 2px 10px; border-radius: 12px; font-size: 0.8rem; white-space: nowrap;")
  end
end