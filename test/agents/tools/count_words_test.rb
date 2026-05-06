require "test_helper"

class Tools::CountWordsTest < ActiveSupport::TestCase
  should "count whitespace-separated tokens" do
    response = Tools::CountWords.new.call(text: "Hello world this is Ruby")

    assert_kind_of Langchain::ToolResponse, response
    assert_equal "5", response.content
  end

  should "treat empty and whitespace-only text as zero" do
    assert_equal "0", Tools::CountWords.new.call(text: "").content
    assert_equal "0", Tools::CountWords.new.call(text: "   \n  ").content
  end

  should "count tokens across multiple lines and indentation" do
    text = "# Heading\n\nFirst paragraph here.\n\n- bullet one\n- bullet two"

    assert_equal "11", Tools::CountWords.new.call(text: text).content
  end
end
