# frozen_string_literal: true

class ContentReviewAgent < ApplicationAgent
  BASE_INSTRUCTIONS = <<~PROMPT.freeze
    Review the article and propose improvements. Focus on:
    grammar, clarity, tone, and structure.

    You may call count_words if length is relevant to a suggestion.
    When you are done, call submit_suggestions exactly once with all suggestions.

    Each suggestion has:
      - category: one of "grammar", "clarity", "tone", "structure"
      - original_text: the exact text from the article that needs improvement (copy it exactly)
      - suggested_text: your suggested replacement
      - explanation: brief explanation of why this change improves the article
  PROMPT

  def review(article)
    payload = run(article: article)
    suggestions = payload && payload[:suggestions]
    return [] unless suggestions.is_a?(Array)

    suggestions.map { |s| normalize(s) }
  end

  protected

  def system_prompt
    "#{setting.content_review_prompt}\n\n#{BASE_INSTRUCTIONS}"
  end

  def tools
    [ Tools::CountWords.new ]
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
