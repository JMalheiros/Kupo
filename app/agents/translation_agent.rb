# frozen_string_literal: true

class TranslationAgent < ApplicationAgent
  BASE_INSTRUCTIONS = <<~PROMPT.freeze
    Translate the article title and body to the target language given in the user message.
    Preserve all markdown formatting exactly as-is (headings, lists, bold, italic, blockquotes, etc.).
    Do NOT modify any [[...]] placeholder tokens — keep them exactly in place.

    When you are done, call submit_translation exactly once with the translated title and body.
  PROMPT

  def translate(article, language:)
    @preserver = MarkdownPreserver.new(article.body)
    @prepared_body = @preserver.extract

    payload = run(article: article, language: language)
    return nil if payload.nil?
    return nil if payload[:title].blank? || payload[:body].blank?

    {
      "title" => payload[:title],
      "body"  => @preserver.restore(payload[:body])
    }
  end

  protected

  def system_prompt
    "#{setting.translation_prompt}\n\n#{BASE_INSTRUCTIONS}"
  end

  def submit_tool
    Tools::SubmitTranslation
  end

  def user_message(article:, language:)
    language_name = ArticleTranslation::LANGUAGES.fetch(language)

    <<~MSG
      Translate the article below to #{language_name}.

      Article title: #{article.title}
      Article body:
      #{@prepared_body}
    MSG
  end
end
