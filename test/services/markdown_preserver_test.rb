# frozen_string_literal: true

require "test_helper"

class MarkdownPreserverTest < ActiveSupport::TestCase
  should "extract and restore fenced code blocks" do
    markdown = "Some text\n\n```ruby\ndef hello\n  puts 'world'\nend\n```\n\nMore text"

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/```ruby/, extracted)
    assert_includes extracted, "Some text"
    assert_includes extracted, "More text"

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "extract and restore multiple fenced code blocks" do
    markdown = "Text 1\n\n```ruby\ncode1\n```\n\nText 2\n\n```js\ncode2\n```\n\nText 3"

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/```/, extracted)

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "extract and restore fenced code blocks without language" do
    markdown = "Text\n\n```\nplain code\n```\n\nMore"

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/```/, extracted)

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "extract and restore inline code" do
    markdown = "Use the `puts` method to print `nil` values."

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/`puts`/, extracted)
    assert_no_match(/`nil`/, extracted)

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "extract and restore link URLs while keeping text for translation" do
    markdown = "Click [here](https://example.com) for more."

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(%r{https://example\.com}, extracted)
    assert_includes extracted, "[here]"

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "extract and restore image URLs while keeping alt text for translation" do
    markdown = "![My image](photo.png)"

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/photo\.png/, extracted)
    assert_includes extracted, "![My image]"

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "handle complex markdown with all element types" do
    markdown = <<~MD.chomp
      # Title

      Some text with `inline code` and [a link](https://example.com).

      ```ruby
      def method
        puts 'hello'
      end
      ```

      More text with ![an image](img.png) here.

      - List item with `code`
      - Another item
    MD

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_no_match(/```ruby/, extracted)
    assert_no_match(/`inline code`/, extracted)
    assert_no_match(%r{https://example\.com}, extracted)
    assert_no_match(/img\.png/, extracted)
    assert_includes extracted, "# Title"
    assert_includes extracted, "- List item with"
    assert_includes extracted, "- Another item"

    restored = preserver.restore(extracted)
    assert_equal markdown, restored
  end

  should "handle markdown with no special elements" do
    markdown = "Just plain text with **bold** and *italic*."

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    assert_equal markdown, extracted
    assert_equal markdown, preserver.restore(extracted)
  end

  should "handle nil markdown" do
    preserver = MarkdownPreserver.new(nil)
    assert_equal "", preserver.extract
  end

  should "handle empty markdown" do
    preserver = MarkdownPreserver.new("")
    assert_equal "", preserver.extract
  end

  should "preserve translated text while restoring protected elements" do
    markdown = "Hello world\n\n```ruby\nputs 'hi'\n```\n\nGoodbye"

    preserver = MarkdownPreserver.new(markdown)
    extracted = preserver.extract

    translated = extracted.gsub("Hello world", "Ola mundo").gsub("Goodbye", "Adeus")

    restored = preserver.restore(translated)
    assert_includes restored, "Ola mundo"
    assert_includes restored, "Adeus"
    assert_includes restored, "```ruby\nputs 'hi'\n```"
  end
end
