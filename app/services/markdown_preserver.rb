# frozen_string_literal: true

class MarkdownPreserver
  FENCED_CODE_BLOCK_RE = /(^```[^\n]*\n.*?\n```$)/m
  INLINE_CODE_RE = /(`[^`\n]+`)/
  IMAGE_URL_RE = /!\[([^\]]*)\]\(([^)]+)\)/
  LINK_URL_RE = /(?<!!)\[([^\]]*)\]\(([^)]+)\)/

  def initialize(markdown)
    @markdown = markdown || ""
    @protected = {}
    @counter = 0
  end

  def extract
    result = @markdown.dup
    result = extract_fenced_code_blocks(result)
    result = extract_inline_code(result)
    result = extract_image_urls(result)
    result = extract_link_urls(result)
    result
  end

  def restore(translated)
    result = translated.dup
    @protected.each do |placeholder, original|
      result = result.gsub(placeholder) { original }
    end
    result
  end

  private

  def extract_fenced_code_blocks(text)
    text.gsub(FENCED_CODE_BLOCK_RE) do |match|
      placeholder = next_placeholder("CODEBLOCK")
      @protected[placeholder] = match
      placeholder
    end
  end

  def extract_inline_code(text)
    text.gsub(INLINE_CODE_RE) do |match|
      placeholder = next_placeholder("INLINECODE")
      @protected[placeholder] = match
      placeholder
    end
  end

  def extract_image_urls(text)
    text.gsub(IMAGE_URL_RE) do
      alt = Regexp.last_match(1)
      url = Regexp.last_match(2)
      placeholder = next_placeholder("URL")
      @protected[placeholder] = url
      "![#{alt}](#{placeholder})"
    end
  end

  def extract_link_urls(text)
    text.gsub(LINK_URL_RE) do
      link_text = Regexp.last_match(1)
      url = Regexp.last_match(2)
      placeholder = next_placeholder("URL")
      @protected[placeholder] = url
      "[#{link_text}](#{placeholder})"
    end
  end

  def next_placeholder(type)
    @counter += 1
    "[[#{type}_#{@counter}]]"
  end
end
