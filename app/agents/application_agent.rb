# frozen_string_literal: true

class ApplicationAgent
  class AgentError < StandardError; end
  class NoResultError < AgentError; end

  def initialize(user)
    @user = user
    @setting = Setting.for(user)
  end

  protected

  attr_reader :user, :setting

  def system_prompt
    raise NotImplementedError, "#{self.class.name} must implement #system_prompt"
  end

  def tools
    []
  end

  def submit_tool
    raise NotImplementedError, "#{self.class.name} must implement #submit_tool"
  end

  def user_message(**)
    raise NotImplementedError, "#{self.class.name} must implement #user_message"
  end

  def run(**inputs)
    captured = nil
    submit = submit_tool.new { |payload| captured = payload }

    call_assistant(submit, user_message(**inputs))

    if captured.nil?
      raise NoResultError, "#{self.class.name} finished without calling #{submit_tool.name}"
    end

    captured
  rescue StandardError => e
    Rails.logger.error("#{self.class.name} agent error: #{e.class} - #{e.message}")
    nil
  end

  def call_assistant(submit, content)
    Langchain::Assistant.new(
      llm: LangchainClient.for_user(@user),
      instructions: system_prompt,
      tools: tools + [ submit ]
    ).add_message_and_run!(content: content)
  end
end
