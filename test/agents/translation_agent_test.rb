require "test_helper"

class TranslationAgentTest < ActiveSupport::TestCase
  setup do
    @user = create(:user)
    @article = create(:article, :draft, title: "Meu Artigo", body: "Este e um artigo sobre Ruby.")
  end

  should "return string-keyed translation hash" do
    agent = TranslationAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(title: "My Article", body: "This is an article about Ruby.")
    end

    result = agent.translate(@article, language: "en")

    assert_equal "My Article", result["title"]
    assert_equal "This is an article about Ruby.", result["body"]
  end

  should "return nil when the submit tool is never called" do
    agent = TranslationAgent.new(@user)
    agent.define_singleton_method(:call_assistant) { |_submit, _content| nil }

    Rails.logger.stubs(:error)
    assert_nil agent.translate(@article, language: "en")
  end

  should "return nil when the submitted title or body is blank" do
    agent = TranslationAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(title: "", body: "")
    end

    assert_nil agent.translate(@article, language: "en")
  end

  should "include the target language name in the user message" do
    captured_content = nil
    agent = TranslationAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, content|
      captured_content = content
      submit.call(title: "t", body: "b")
    end

    agent.translate(@article, language: "pt-BR")

    expected_language = ArticleTranslation::LANGUAGES.fetch("pt-BR")
    assert_match(/#{Regexp.escape(expected_language)}/, captured_content)
  end

  should "include the user's editable translation_prompt in the system prompt" do
    Setting.for(@user).update!(translation_prompt: "TRANSLATOR-PERSONA")
    agent = TranslationAgent.new(@user)

    assert_match(/TRANSLATOR-PERSONA/, agent.send(:system_prompt))
  end

  should "extract markdown placeholders before sending and restore after receiving" do
    @article.update!(body: "Read the [docs](https://example.com).")

    sent_body = nil
    agent = TranslationAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, content|
      sent_body = content
      submit.call(title: "T", body: "Leia [docs]([[URL_1]]).")
    end

    result = agent.translate(@article, language: "en")

    refute_match(/example\.com/, sent_body, "expected MarkdownPreserver to replace the link before LLM call")
    assert_match(/\[\[URL_1\]\]/, sent_body, "expected the [[URL_1]] placeholder in the LLM input")
    assert_match(%r{example\.com}, result["body"], "expected MarkdownPreserver#restore to put the link back")
  end
end
