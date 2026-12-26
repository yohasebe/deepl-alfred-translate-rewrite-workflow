# frozen_string_literal: true

require "minitest/autorun"
require "fileutils"
require "json"
require "open3"
require "tmpdir"

require_relative "workflow_dir"

# Checks the scripts stored in the workflow's info.plist: input has to reach
# them as arguments, never as part of the script text.
class TestScriptInput < Minitest::Test
  TRANSLATE = "02ED5B42"
  UPDATE_CHECK = "40422C3B"
  WRAP_JAPANESE = "13FD8930"
  TEXT = "日本語 \#{1+1} $(echo test) `echo test` \" ' \\\nTEXT\n  end"

  def scripts
    @scripts ||= begin
      json, status = Open3.capture2("plutil", "-convert", "json", "-o", "-", File.join(ALFRED_WORKFLOW_DIR, "info.plist"))
      assert status.success?
      JSON.parse(json)["objects"].map { |object| [object["uid"][0, 8], object["config"] || {}] }
          .select { |_, config| config.key?("script") }.to_h
    end
  end

  # Runs a script the way the workflow does, after the given Ruby stubs.
  def run_script(uid, *args, stub:, env: {})
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "stub.rb"), stub)
      File.write(File.join(dir, "script.rb"), scripts.fetch(uid)["script"])
      env = {"LANG" => nil, "LC_ALL" => nil, "LC_CTYPE" => nil, "RUBYOPT" => nil}.merge(env)
      out, err, status = Open3.capture3(env, "/usr/bin/ruby", "-r", "./stub.rb", "script.rb", *args, chdir: dir)
      assert status.success?, err
      out.dup.force_encoding("UTF-8")
    end
  end

  def test_no_script_contains_a_placeholder
    refute_empty scripts
    scripts.each { |uid, config| refute_match(/\{(query|var:|clipboard)/, config["script"], uid) }
  end

  def test_text_reaches_the_translation_as_an_argument
    assert_equal 1, scripts.fetch(TRANSLATE)["scriptargtype"]
    stub = 'File.write("alfred-deepl.rb", "def execute_query(original_text:, **); print original_text; end")'
    assert_equal TEXT, run_script(TRANSLATE, TEXT, stub: stub)
  end

  UPDATE_STUB = <<~'RUBY'
    require "open-uri"
    require "stringio"
    require "json"
    def URI.open(url)
      puts JSON.generate(["fetch", url])
      StringIO.new("9.9.9 $(echo test)")
    end
    def system(*argv)
      puts JSON.generate(argv)
      true
    end
    def `(command)
      raise "a shell was about to run: #{command[0, 40]}"
    end
  RUBY

  def update_check(repo)
    run_script(UPDATE_CHECK, stub: UPDATE_STUB, env: {"github_repo" => repo, "alfred_workflow_version" => "1.0.0"})
      .lines.map { |line| JSON.parse(line) }
  end

  def test_update_check_passes_values_as_arguments
    ["https://github.com/owner/-repo", "github.com/owner/-repo/"].each do |repo|
      fetch, dialog = update_check(repo)
      assert_equal "https://raw.githubusercontent.com/owner/-repo/main/version.txt", fetch[1]
      assert_equal ["--", "-repo", "9.9.9 $(echo test)", "https://github.com/owner/-repo"], dialog.last(4)
    end
  end

  def test_update_check_ignores_other_addresses
    ["https://example.invalid/github.com/owner/repo", "https://github.com/owner/repo/x", "https://github.com/owner",
     "github.com/owner/..", "github.com/./repo", ""].each do |repo|
      assert_empty update_check(repo), repo
    end
  end

  def test_japanese_text_is_wrapped_without_a_language_setting
    stub = 'def `(command); raise "unexpected command: #{command}"; end'
    out = run_script(WRAP_JAPANESE, "あああああ、いいいいいい", stub: stub, env: {"ja_text_width" => "6"})
    assert_equal "あああああ、\nいいいいいい", out
  end

  UPLOAD_STUB = <<~'RUBY'
    require "./deepl-api.rb"
    def DeepL.post_multipart(*)
      nil
    end
    def DeepL.parse_json(_response)
      JSON.parse(ENV["synthetic_response"])
    end
  RUBY

  # Returns the message and whether the upload was recorded.
  def upload(response)
    Dir.mktmpdir do |dir|
      FileUtils.cp(Dir[File.join(ALFRED_WORKFLOW_DIR, "*.rb")], dir)
      File.write(File.join(dir, "stub.rb"), UPLOAD_STUB)
      File.write(File.join(dir, "sample.txt"), "sample")
      env = {"alfred_workflow_data" => dir, "synthetic_response" => JSON.generate(response), "RUBYOPT" => nil}
      out, = Open3.capture2(env, "/usr/bin/ruby", "-r", "./stub.rb", "alfred-deepl-upload.rb",
                            "synthetic", "EN", "JA", File.join(dir, "sample.txt"), "", "", chdir: dir)
      [out.dup.force_encoding("UTF-8"), File.exist?(File.join(dir, "deepl-doc-temp.json"))]
    end
  end

  def test_upload_needs_a_usable_id_and_key
    [{"document_id" => "ID"}, {"document_id" => "ID", "document_key" => nil}, {"document_id" => "ID", "document_key" => ""},
     {"document_id" => "ID", "document_key" => " "}, {"document_id" => "", "document_key" => "KEY"}].each do |response|
      message, recorded = upload(response)
      assert_includes message, "Upload failed", response
      refute recorded, response
    end

    message, recorded = upload({"document_id" => "ID", "document_key" => "KEY"})
    assert_includes message, "has been uploaded"
    assert recorded
  end
end
