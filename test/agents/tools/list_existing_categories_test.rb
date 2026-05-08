require "test_helper"

class Tools::ListExistingCategoriesTest < ActiveSupport::TestCase
  should "return category names sorted alphabetically as JSON" do
    create(:category, name: "Ruby")
    create(:category, name: "Architecture")
    create(:category, name: "Testing")

    result = Tools::ListExistingCategories.new.call

    assert_kind_of Langchain::ToolResponse, result
    assert_equal %w[Architecture Ruby Testing], JSON.parse(result.content)
  end

  should "return an empty list when no categories exist" do
    Category.delete_all

    result = Tools::ListExistingCategories.new.call

    assert_equal [], JSON.parse(result.content)
  end
end
