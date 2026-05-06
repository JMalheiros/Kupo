# frozen_string_literal: true

module Tools
  class SubmitSuggestions
    extend Langchain::ToolDefinition

    define_function :call, description: "Submit review suggestions." do
      property :suggestions, type: "array", description: "List of suggestions.", required: true do
        item type: "object", description: "A single suggestion." do
          property :category,       type: "string", description: "Suggestion category.", required: true
          property :original_text,  type: "string", description: "Exact text being changed (or empty for additions).", required: true
          property :suggested_text, type: "string", description: "Replacement or addition.", required: true
          property :explanation,    type: "string", description: "Why this change improves the article.", required: true
        end
      end
    end

    def initialize(&capture)
      raise ArgumentError, "Tools::SubmitSuggestions requires a capture block" unless capture
      @capture = capture
    end

    def call(suggestions:)
      @capture.call(suggestions: suggestions)
      tool_response(content: "ok")
    end
  end
end
