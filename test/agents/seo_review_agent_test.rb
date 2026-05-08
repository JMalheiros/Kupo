require "test_helper"

class SeoReviewAgentTest < ActiveSupport::TestCase
  setup do
    @user = create(:user)
    @article = create(:article, :draft, title: "My Article", body: "Body text here.")
  end

  should "return suggestions normalized to symbol-keyed hashes" do
    fake = [
      { "category" => "title", "original_text" => "My Article", "suggested_text" => "Ruby on Rails Guide", "explanation" => "More descriptive" }
    ]

    agent = SeoReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(suggestions: fake)
    end

    result = agent.review(@article)

    assert_equal 1, result.length
    assert_equal "title",                 result.first[:category]
    assert_equal "My Article",            result.first[:original_text]
    assert_equal "Ruby on Rails Guide",   result.first[:suggested_text]
    assert_equal "More descriptive",      result.first[:explanation]
  end

  should "return [] when the submit tool is never called" do
    agent = SeoReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) { |_submit, _content| nil }

    Rails.logger.stubs(:error)
    assert_equal [], agent.review(@article)
  end

  should "include the user's editable seo_review_prompt in the system prompt" do
    Setting.for(@user).update!(seo_review_prompt: "SEO-PERSONA")
    agent = SeoReviewAgent.new(@user)

    assert_match(/SEO-PERSONA/, agent.send(:system_prompt))
  end

  should "register list_existing_categories as a tool" do
    agent = SeoReviewAgent.new(@user)
    tool_classes = agent.send(:tools).map(&:class)

    assert_includes tool_classes, Tools::ListExistingCategories
  end

  should "include article title and body in the user message" do
    captured_content = nil
    agent = SeoReviewAgent.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, content|
      captured_content = content
      submit.call(suggestions: [])
    end

    agent.review(@article)

    assert_match(/My Article/, captured_content)
    assert_match(/Body text here/, captured_content)
  end
end
