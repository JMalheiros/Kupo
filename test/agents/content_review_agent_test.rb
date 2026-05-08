require "test_helper"

class ContentReviewAgentTest < ActiveSupport::TestCase
  setup do
    @user = create(:user)
    @article = create(:article, :draft, title: "My Article", body: "This is teh article body.")
  end

  should "return suggestions normalized to symbol-keyed hashes" do
    fake = [
      { "category" => "grammar", "original_text" => "teh", "suggested_text" => "the", "explanation" => "typo" }
    ]

    agent = ContentReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(suggestions: fake)
    end

    result = agent.review(@article)

    assert_equal 1, result.length
    assert_equal "grammar", result.first[:category]
    assert_equal "teh",     result.first[:original_text]
    assert_equal "the",     result.first[:suggested_text]
    assert_equal "typo",    result.first[:explanation]
  end

  should "return [] when the agent submits an empty list" do
    agent = ContentReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(suggestions: [])
    end

    assert_equal [], agent.review(@article)
  end

  should "return [] when the submit tool is never called" do
    agent = ContentReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) { |_submit, _content| nil }

    Rails.logger.stubs(:error)
    assert_equal [], agent.review(@article)
  end

  should "include the user's editable content_review_prompt in the system prompt" do
    Setting.for(@user).update!(content_review_prompt: "REVIEWER-PERSONA")
    agent = ContentReviewAgent.new(@user)

    assert_match(/REVIEWER-PERSONA/, agent.send(:system_prompt))
  end

  should "include article title and body in the user message" do
    captured_content = nil
    agent = ContentReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, content|
      captured_content = content
      submit.call(suggestions: [])
    end

    agent.review(@article)

    assert_match(/My Article/, captured_content)
    assert_match(/teh article body/, captured_content)
  end

  should "register count_words as a tool" do
    agent = ContentReviewAgent.new(@user)
    tool_classes = agent.send(:tools).map(&:class)

    assert_includes tool_classes, Tools::CountWords
  end
end
