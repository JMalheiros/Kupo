require "test_helper"

class ApplicationAgentTest < ActiveSupport::TestCase
  setup do
    @user = create(:user)
  end

  should "raise NotImplementedError for unimplemented hooks" do
    agent = ApplicationAgent.new(@user)
    assert_raises(NotImplementedError) { agent.send(:system_prompt) }
    assert_raises(NotImplementedError) { agent.send(:submit_tool) }
    assert_raises(NotImplementedError) { agent.send(:user_message) }
  end

  should "return [] for the default tools list" do
    agent = ApplicationAgent.new(@user)
    assert_equal [], agent.send(:tools)
  end

  should "return the captured payload when the submit tool is called during the run" do
    agent_klass = build_agent_klass(FakeSubmit)
    agent = agent_klass.new(@user)
    agent.define_singleton_method(:call_assistant) do |submit, _content|
      submit.call(value: "captured!")
    end

    result = agent.send(:run)
    assert_equal({ value: "captured!" }, result)
  end

  should "return nil and log when the submit tool is never called" do
    agent_klass = build_agent_klass(FakeSubmit)
    agent = agent_klass.new(@user)
    agent.define_singleton_method(:call_assistant) do |_submit, _content|
      # do nothing — simulate model finishing without calling submit
    end

    Rails.logger.expects(:error).with(regexp_matches(/finished without calling/))
    assert_nil agent.send(:run)
  end

  class FakeSubmit
    extend Langchain::ToolDefinition
    define_function :call, description: "fake submit" do
      property :value, type: "string", required: true
    end

    def initialize(&capture)
      @capture = capture
    end

    def call(value:)
      @capture.call(value: value)
      tool_response(content: "ok")
    end
  end

  private

  def build_agent_klass(submit_klass)
    Class.new(ApplicationAgent) do
      define_method(:system_prompt) { "sys" }
      define_method(:user_message) { |**| "msg" }
      define_method(:submit_tool) { submit_klass }
    end
  end
end
