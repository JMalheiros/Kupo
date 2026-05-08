# frozen_string_literal: true

module Tools
  class ListExistingCategories
    extend Langchain::ToolDefinition

    define_function :call, description: "List all categories used by the publication, sorted alphabetically."

    def call
      tool_response(content: Category.order(:name).pluck(:name).to_json)
    end
  end
end
