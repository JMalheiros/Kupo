require "test_helper"

class Tools::SubmitTranslationTest < ActiveSupport::TestCase
  should "yield title and body to the capture block when called" do
    captured = nil
    tool = Tools::SubmitTranslation.new { |payload| captured = payload }

    response = tool.call(title: "My Article", body: "Body text.")

    assert_equal({ title: "My Article", body: "Body text." }, captured)
    assert_kind_of Langchain::ToolResponse, response
    assert_equal "ok", response.content
  end

  should "raise without a capture block" do
    assert_raises(ArgumentError) { Tools::SubmitTranslation.new }
  end
end
