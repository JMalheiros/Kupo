# frozen_string_literal: true

module Tools
  class SubmitTranslation
    extend Langchain::ToolDefinition

    define_function :call, description: "Submit the translated article." do
      property :title, type: "string", description: "Translated article title.", required: true
      property :body,  type: "string", description: "Translated article body (markdown).", required: true
    end

    def initialize(&capture)
      raise ArgumentError, "Tools::SubmitTranslation requires a capture block" unless capture
      @capture = capture
    end

    def call(title:, body:)
      @capture.call(title: title, body: body)
      tool_response(content: "ok")
    end
  end
end
