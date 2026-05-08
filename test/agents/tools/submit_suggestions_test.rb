require "test_helper"

class Tools::SubmitSuggestionsTest < ActiveSupport::TestCase
  should "yield the suggestions array to the capture block when called" do
    captured = nil
    tool = Tools::SubmitSuggestions.new { |payload| captured = payload }
    suggestions = [
      { "category" => "grammar", "original_text" => "teh", "suggested_text" => "the", "explanation" => "typo" }
    ]

    response = tool.call(suggestions: suggestions)

    assert_equal({ suggestions: suggestions }, captured)
    assert_kind_of Langchain::ToolResponse, response
    assert_equal "ok", response.content
  end

  should "raise without a capture block" do
    assert_raises(ArgumentError) { Tools::SubmitSuggestions.new }
  end
end
