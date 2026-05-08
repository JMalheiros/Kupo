# frozen_string_literal: true

module Tools
  class CountWords
    extend Langchain::ToolDefinition

    define_function :call, description: "Count whitespace-separated words in a text snippet." do
      property :text, type: "string", description: "Text whose words should be counted.", required: true
    end

    def call(text:)
      tool_response(content: text.to_s.scan(/\S+/).size.to_s)
    end
  end
end
