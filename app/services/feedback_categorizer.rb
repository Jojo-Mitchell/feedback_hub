class FeedbackCategorizer
  API_URL = "https://api.anthropic.com/v1/messages"
  MODEL = "claude-haiku-5-5"
  VALID_CATEGORIES = %w[bug feature_request improvement question other].freeze

  def initialize(title:, description:)
    @title = title
    @description = description
  end

  def call
    response = request_categorization
    parse_response(response)
  rescue Faraday::Error => e
    { error: "Request failed: #{e.message}" }
  end

  private

  def request_categorization
    Faraday.post(API_URL) do |req|
      req.headers["x-api-key"] = ENV["ANTHROPIC_API_KEY"]
      req.headers["anthropic-version"] = "2023-06-01"
      req.headers["content-type"] = "application/json"
      req.body = request_body.to_json
    end
  end

  def request_body
    {
      model: MODEL,
      max_tokens: 150,
      messages: [{ role: "user", content: prompt }]
    }
  end

  def prompt
    <<~PROMPT
      You are categorizing product feedback. Respond with ONLY a JSON object,
      no other text, with exactly two keys:
      - "category": one of #{VALID_CATEGORIES.join(", ")}
      - "confidence": a number from 0 to 1 for how confident you are

      Feedback title: #{@title}
      Feedback description: #{@description}
    PROMPT
  end

  def parse_response(response)
    return { error: "API returned status #{response.status}" } unless response.success?

    body = JSON.parse(response.body)
    text = body.dig("content", 0, "text")
    return { error: "No text in AI response" } if text.nil?

    result = JSON.parse(text)
    category = result["category"]
    confidence = result["confidence"]

    unless VALID_CATEGORIES.include?(category)
      return { error: "AI returned invalid category: #{category.inspect}" }
    end

    { category: category, confidence: confidence }
  rescue JSON::ParserError => e
    { error: "Could not parse AI response: #{e.message}" }
  end
end