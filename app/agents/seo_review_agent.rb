# frozen_string_literal: true

class SeoReviewAgent < ApplicationAgent
  BASE_INSTRUCTIONS = <<~PROMPT.freeze
    Review the article and propose SEO and discoverability improvements.
    Focus on: title improvements, SEO optimization, summary/excerpt, and tags/categories.

    Call list_existing_categories to suggest taxonomy that already exists.
    When you are done, call submit_suggestions exactly once with all suggestions.

    Each suggestion has:
      - category: one of "title", "seo", "summary", "tags", "markdown"
      - original_text: the current text being improved (or empty string for new additions like tags)
      - suggested_text: your suggested improvement or addition
      - explanation: brief explanation of why this improves the article's reach
  PROMPT

  def review(article)
    payload = run(article: article)
    suggestions = payload && payload[:suggestions]
    return [] unless suggestions.is_a?(Array)

    suggestions.map { |s| normalize(s) }
  end

  protected

  def system_prompt
    "#{setting.seo_review_prompt}\n\n#{BASE_INSTRUCTIONS}"
  end

  def tools
    [ Tools::ListExistingCategories.new ]
  end

  def submit_tool
    Tools::SubmitSuggestions
  end

  def user_message(article:)
    <<~MSG
      Article title: #{article.title}
      Article body:
      #{article.body}
    MSG
  end

  private

  def normalize(suggestion)
    {
      category:       suggestion["category"]       || suggestion[:category],
      original_text:  suggestion["original_text"]  || suggestion[:original_text],
      suggested_text: suggestion["suggested_text"] || suggestion[:suggested_text],
      explanation:    suggestion["explanation"]    || suggestion[:explanation]
    }
  end
end
