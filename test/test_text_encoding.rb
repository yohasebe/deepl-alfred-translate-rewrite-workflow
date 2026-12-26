# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "open3"
require "rbconfig"

require_relative "workflow_dir"

# Runs the workflow's translation step as its own process, because the locale
# is read when Ruby starts. The request to DeepL is replaced by a stub that
# returns the payload, so nothing is sent.
class TestTextEncoding < Minitest::Test
  TEXT = "日本語 café \#{1+1} $(echo test)\nTEXT\n「猫」"
  CONTEXT = "文脈 é"
  INSTRUCTION = "丁寧に é"

  SCRIPT = <<~'RUBY'
    require "./alfred-deepl.rb"

    def translate(_auth_key, payload)
      {"text" => JSON.generate(payload), "detected_source_language" => "EN"}
    end

    def DeepL.supports?(*)
      true
    end

    def DeepL.new_request(*)
      raise "a request was about to be sent"
    end

    execute_query(original_text: ARGV[0].to_s, auth_key: "synthetic", mode: "translate",
                  primary_lang: "EN", secondary_lang: "JA", show_original_text: "false",
                  max_characters: ENV["max_characters"], split_sentences: "0",
                  preserve_formatting: "0", formality: "", context: ENV["context"])
  RUBY

  def run_with(lang, max_characters: 1000)
    env = {"LANG" => lang, "LC_ALL" => nil, "LC_CTYPE" => nil, "RUBYOPT" => nil,
           "context" => CONTEXT, "custom_instructions" => INSTRUCTION,
           "max_characters" => max_characters.to_s,
           "model_type" => nil, "rewrite_engine" => nil}
    out, err, = Open3.capture3(env, RbConfig.ruby, "-e", SCRIPT, TEXT, chdir: ALFRED_WORKFLOW_DIR)
    [out.dup.force_encoding("UTF-8"), err]
  end

  {"unset" => nil, "c" => "C", "utf8" => "en_US.UTF-8"}.each do |name, lang|
    define_method("test_text_arrives_unchanged_with_lang_#{name}") do
      out, err = run_with(lang)
      assert out.start_with?("{"), out + err
      payload = JSON.parse(out)
      assert_equal [TEXT], payload["text"]
      assert_equal CONTEXT, payload["context"]
      assert_equal [INSTRUCTION], payload["custom_instructions"]
    end

    define_method("test_limit_counts_characters_with_lang_#{name}") do
      out, = run_with(lang, max_characters: TEXT.length - 1)
      assert_includes out, "contains #{TEXT.length} characters"
    end
  end
end
