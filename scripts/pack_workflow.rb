#!/usr/bin/env ruby
# frozen_string_literal: true

# Build the distribution bundle from an explicit allowlist.
#
#   ruby scripts/pack_workflow.rb            # check only
#   ruby scripts/pack_workflow.rb --write    # check, then write the bundle
#
# Why not Alfred's GUI export: it puts everything in the workflow directory
# except prefs.plist into the zip, so anything a run leaves behind ships:
# recordings, logs, editor backups. "Look at the folder before exporting" is
# not a control.
#
# The check runs in BOTH directions, and either one failing stops the build:
#
#   listed but missing  -> we would ship an incomplete workflow
#   present but unknown -> we would ship something nobody decided to ship
#
# One direction is not enough. A workflow without its icon.png installs fine,
# so a missing file would ship without anyone noticing.
#
# Fixed content is listed by name. Only the places where Alfred generates the
# names are matched by pattern: it writes `<object-uid>.png` beside the
# workflow when a node is given an icon, so "every png at the root" would be
# the wrong rule.

require "fileutils"
require "json"
require "set"
require "tmpdir"
require "zlib"

# The installed workflow folder has to be supplied. It is deliberately not
# defaulted here: the path would say which sync folder its author keeps Alfred's
# preferences in and which installed copy of the workflow is theirs, and neither
# belongs in a public repository. Set it in the shell, or in a gitignored .envrc.
WF = ENV["ALFRED_WORKFLOW_DIR"].to_s
if WF.empty?
  warn <<~USAGE
    ALFRED_WORKFLOW_DIR is not set, and there is no default.

      export ALFRED_WORKFLOW_DIR=".../Alfred.alfredpreferences/workflows/user.workflow.<uid>"
      ruby scripts/pack_workflow.rb [--write]

    To find the folder: right-click the workflow in Alfred and choose
    "Open in Finder".
  USAGE
  exit 2
end
unless File.directory?(WF)
  warn "ALFRED_WORKFLOW_DIR is not a directory: #{WF}"
  exit 2
end

REPO = File.expand_path("..", __dir__)
BUNDLE = File.join(REPO, "deepl-alfred-translate-rewrite.alfredworkflow")

# --- the allowlist ----------------------------------------------------------

# Everything this workflow ships that has a fixed name.
NAMED = %w[
  alfred-deepl.rb alfred-deepl-usage.rb alfred-deepl-upload.rb
  alfred-deepl-download.rb alfred-deepl-check-uploaded.rb alfred-deepl-webui.rb
  deepl-api.rb deepl-key.rb config.rb
  alfred-deepl-ocr.js
  info.plist webui.html icon.png icon-mini.png LICENSE README.md
].freeze

# Where the repo tracks the workflow's files, or nil. This repository ships the
# bundle only and does not track the workflow's files separately.
SOURCE = nil

# Alfred generates these names; they cannot be listed.
OBJECT_ICON = /\A([0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12})\.png\z/.freeze

# The uids of the objects in the workflow, as plutil reads them. An icon named
# after a uid that is not among them belongs to a node that no longer exists.
# A List Filter item's image is written by Alfred as
# `List Filter Images/<40 hex digits>.png` and named in info.plist as its
# `imagefile`. Images no item names are left behind by edits, so only the named
# ones ship.
LIST_FILTER_IMAGE = %r{\AList Filter Images/([^/]+)\.png\z}.freeze

def list_filter_images(workflow_dir)
  plist = File.join(workflow_dir, "info.plist")
  return Set.new unless File.exist?(plist)

  File.read(plist).scan(/([0-9A-Fa-f]{40})\.png/).flatten.map(&:downcase).to_set
end

def object_uids(workflow_dir)
  plist = File.join(workflow_dir, "info.plist")
  return Set.new unless File.exist?(plist)

  json = IO.popen(["plutil", "-convert", "json", "-o", "-", plist], err: File::NULL, &:read)
  JSON.parse(json).fetch("objects", []).map { |o| o["uid"].to_s.upcase }.to_set
rescue JSON::ParserError
  Set.new
end

# Deliberately never shipped. Named so that finding one is not a surprise.
EXCLUDED = ["prefs.plist"].freeze

# --- gather -----------------------------------------------------------------

on_disk = Dir.glob("#{WF}/**/*", File::FNM_DOTMATCH)
          .select { |p| File.file?(p) }
          .map { |p| p.sub("#{WF}/", "") }
          .sort

uids = object_uids(WF)
listed_images = list_filter_images(WF)
allowed = on_disk.select do |f|
  NAMED.include?(f) ||
    (f =~ OBJECT_ICON && uids.include?(Regexp.last_match(1).upcase)) ||
    (f =~ LIST_FILTER_IMAGE && listed_images.include?(Regexp.last_match(1).downcase))
end
excluded = on_disk.select { |f| EXCLUDED.include?(f) }
unknown  = on_disk - allowed - excluded
missing  = NAMED - on_disk

# Everything below reads a snapshot of the allowed files, not the folder, so a
# file saved while the script runs cannot reach the bundle unchecked.
SNAP = Dir.mktmpdir("pack-checked-")
at_exit { FileUtils.rm_rf(SNAP) }
allowed.each do |f|
  FileUtils.mkdir_p(File.join(SNAP, File.dirname(f)))
  FileUtils.cp(File.join(WF, f), File.join(SNAP, f), preserve: true)
end

puts "workflow folder: #{on_disk.length} files"
puts "  to ship:  #{allowed.length}"
puts "  excluded: #{excluded.length} #{excluded.inspect}"
puts

problems = false

unless missing.empty?
  puts "LISTED BUT MISSING (#{missing.length}) - the bundle would be incomplete:"
  missing.each { |f| puts "  #{f}" }
  puts
  problems = true
end

unless unknown.empty?
  puts "PRESENT BUT UNKNOWN (#{unknown.length}) - nobody decided to ship these:"
  unknown.each { |f| puts "  #{f}" }
  puts "  Either delete them from the workflow folder, or add them to the"
  puts "  allowlist in this script if they genuinely belong in the release."
  puts
  problems = true
end

# The folder is what gets zipped, but source/ is what was reviewed. The two have
# to hold the same files with the same bytes, and source/ has to be committed,
# so that the bundle is the tracked source and nothing else.
if SOURCE.nil?
  puts "NO TRACKED SOURCE - the bundle is not compared with tracked files (SOURCE is nil)."
  puts
else
  tracked = IO.popen(["git", "-C", REPO, "ls-files", "-z", "--", SOURCE], err: File::NULL, &:read)
              .split("\0").map { |p| p.sub(%r{\A#{SOURCE}/}, "") }
  git_ok = $?.success?
  dirty = IO.popen(["git", "-C", REPO, "status", "--porcelain", "--", SOURCE], err: File::NULL, &:read)
  git_ok &&= $?.success?

  if !git_ok
    puts "CANNOT READ source/ FROM GIT - the bundle cannot be compared with the tracked source."
    puts
    problems = true
  else
    unless dirty.empty?
      puts "UNCOMMITTED CHANGES under source/ - commit them before building:"
      dirty.each_line { |l| puts "  #{l.chomp}" }
      puts
      problems = true
    end

    untracked = allowed - tracked
    unless untracked.empty?
      puts "IN THE FOLDER BUT NOT TRACKED IN source/ (#{untracked.length}):"
      untracked.each { |f| puts "  #{f}" }
      puts
      problems = true
    end

    unshipped = tracked - allowed
    unless unshipped.empty?
      puts "TRACKED IN source/ BUT NOT SHIPPED (#{unshipped.length}):"
      unshipped.each { |f| puts "  #{f}" }
      puts
      problems = true
    end

    differing = (allowed & tracked).reject do |f|
      source = File.join(REPO, SOURCE, f)
      File.file?(source) && File.binread(source) == File.binread(File.join(SNAP, f))
    end
    unless differing.empty?
      puts "DIFFERS FROM source/ (#{differing.length}) - copy one over the other, then commit:"
      differing.each { |f| puts "  #{f}" }
      puts
      problems = true
    end
  end
end

# A last look inside, independent of the lists above.
suspicious = allowed.select do |f|
  f =~ /\.(log|mp3|wav|m4a|webm|bak|orig|tmp)\z/i || f =~ %r{(\A|/)(tags|\.DS_Store|data\.json)\z}
end
unless suspicious.empty?
  puts "ALLOWLISTED BUT SUSPICIOUS (#{suspicious.length}): #{suspicious.inspect}"
  problems = true
end

# An image can carry more than its pixels: a comment, the name of the program
# and the machine that made it, a location, or anything at all appended after
# the end. A PNG ships only when it is well formed and made of nothing but the
# chunks that describe how to draw it.
PNG_SIGNATURE = "\x89PNG\r\n\x1a\n".b.freeze
PNG_CHUNKS = %w[IHDR PLTE IDAT IEND tRNS sRGB gAMA cHRM sBIT bKGD pHYs iCCP].freeze

# Returns [reason it cannot ship, or nil; text held in compressed chunks].
def read_png(path)
  data = File.binread(path)
  return ["not a PNG", ""] unless data.start_with?(PNG_SIGNATURE)

  pos = PNG_SIGNATURE.bytesize
  inside = +"".b
  loop do
    return ["truncated", ""] if pos + 12 > data.bytesize

    length = data[pos, 4].unpack1("N")
    type = data[pos + 4, 4]
    return ["truncated", ""] if pos + 12 + length > data.bytesize

    body = data[pos + 8, length]
    return ["damaged #{type.inspect} chunk", ""] unless Zlib.crc32(type + body) == data[pos + 8 + length, 4].unpack1("N")
    return ["carries a #{type.inspect} chunk", ""] unless PNG_CHUNKS.include?(type)

    if type == "iCCP"
      # A colour profile is compressed, and names itself in two-byte characters.
      profile = Zlib::Inflate.inflate(body.split("\0".b, 2)[1].to_s[1..].to_s)
      inside << profile << profile.delete("\0")
    end
    pos += 12 + length
    break if type == "IEND"
  end
  return ["has data after the end of the image", ""] unless pos == data.bytesize

  [nil, inside]
rescue Zlib::Error
  ["has an unreadable colour profile", ""]
end

# What the content checks below read: every byte of every file, and for an
# image the text its compressed chunks hold as well.
bodies = {}
unfit = {}
allowed.each do |f|
  bodies[f] = File.binread(File.join(SNAP, f))
  next unless f =~ /\.png\z/i

  reason, inside = read_png(File.join(SNAP, f))
  unfit[f] = reason if reason
  bodies[f] += inside
end
unless unfit.empty?
  puts "IMAGES THAT HOLD MORE THAN AN IMAGE (#{unfit.length}):"
  unfit.each { |f, reason| puts "  #{f}: #{reason}" }
  puts "  Save the image again without metadata. Only these chunks are accepted:"
  puts "  #{PNG_CHUNKS.join(' ')}"
  puts
  problems = true
end

# Alfred's export excludes exactly one name, prefs.plist. That is a denylist of
# length one: a second file holding a key would ship. An allowlist already
# refuses anything unrecognised, but the files we *do* ship are worth reading -
# a key pasted into a script would pass every check above.
SECRETS = /sk-[A-Za-z0-9_-]{16,}|ghp_[A-Za-z0-9]{20,}|github_pat_|BEGIN (RSA |OPENSSH )?PRIVATE KEY|xox[baprs]-/.freeze
leaking = allowed.select { |f| bodies[f] =~ SECRETS }
unless leaking.empty?
  puts "SECRET-SHAPED STRINGS in files we would ship (#{leaking.length}):"
  leaking.each { |f| puts "  #{f}" }
  problems = true
end

# And the local-environment traces that should not travel either.
traces = allowed.select { |f| bodies[f] =~ %r{/Users/[a-z]}i }
unless traces.empty?
  puts "ABSOLUTE HOME PATHS in files we would ship (#{traces.length}): #{traces.inspect}"
  problems = true
end

if problems
  puts "Refusing to build."
  exit 1
end

puts SOURCE ? "Allowlist, folder and #{SOURCE}/ agree." : "Allowlist agrees with the folder in both directions."

# Hotkeys are the user's to choose. The ones assigned in the installed copy are
# its author's own, so the bundle ships every hotkey object with no keys.
def plist_json(path)
  json = IO.popen(["plutil", "-convert", "json", "-o", "-", path], err: File::NULL, &:read)
  $?.success? ? JSON.parse(json) : abort("cannot read #{path} with plutil")
end

def assigned_hotkeys(plist)
  plist_json(plist).fetch("objects", []).each_with_index.select do |o, _|
    c = o["config"] || {}
    o["type"] == "alfred.workflow.trigger.hotkey" &&
      (c["hotkey"].to_i != 0 || c["hotmod"].to_i != 0 || !c["hotstring"].to_s.empty?)
  end.map(&:last)
end

assigned = assigned_hotkeys(File.join(SNAP, "info.plist"))
puts "hotkeys: #{assigned.length} assigned in the folder, shipped with no keys."

exit 0 unless ARGV.include?("--write")

# --- build ------------------------------------------------------------------

tmp = File.join(Dir.tmpdir, "pack-#{Process.pid}.zip")
File.delete(tmp) if File.exist?(tmp)
# Alfred's own export writes a directory entry for each directory it ships.
# Extractors do not need them, but matching the structure of the artefact
# Alfred produces keeps this bundle from being the odd one out.
dirs = allowed.map { |f| File.dirname(f) }
              .reject { |d| d == "." }
              .flat_map { |d| d.split("/").each_with_object([]) { |part, acc| acc << (acc.empty? ? part : "#{acc.last}/#{part}") } }
              .uniq.sort.map { |d| "#{d}/" }

# The bundle is zipped from a copy of the checked snapshot, in which info.plist
# has its hotkeys cleared. Everything else is the snapshot's own bytes.
stage = Dir.mktmpdir("pack-")
at_exit { FileUtils.rm_rf(stage) }
FileUtils.cp_r(File.join(SNAP, "."), stage, preserve: true)
staged_plist = File.join(stage, "info.plist")
assigned.each do |i|
  [["hotkey", "-integer", "0"], ["hotmod", "-integer", "0"], ["hotstring", "-string", ""]].each do |key, type, value|
    system("plutil", "-replace", "objects.#{i}.config.#{key}", type, value, staged_plist) or abort "plutil failed"
  end
end

Dir.chdir(stage) do
  # -X drops extra attributes so the zip is reproducible between machines.
  args = ["zip", "-X", "-q", tmp] + dirs + allowed
  system(*args) or abort "zip failed"
end

# Verify what was actually written, rather than trusting the command.
written = `unzip -Z1 "#{tmp}"`.lines.map(&:chomp).reject(&:empty?).sort
if written != (dirs + allowed).sort
  puts "the zip does not contain what we asked for:"
  puts "  only in zip:    #{(written - dirs - allowed).inspect}"
  puts "  missing in zip: #{((dirs + allowed) - written).inspect}"
  File.delete(tmp)
  exit 1
end

Dir.mktmpdir do |dir|
  system("unzip", "-q", "-o", tmp, "-d", dir, out: File::NULL) or abort "unzip failed"
  differing = allowed.reject do |f|
    next true if f == "info.plist"
    File.binread(File.join(SNAP, f)) == File.binread(File.join(dir, f))
  end
  unless differing.empty?
    puts "content differs from what was checked: #{differing.inspect}"
    File.delete(tmp)
    exit 1
  end

  # info.plist differs from the checked one by the cleared hotkeys and nothing
  # else. Asked of plutil, which reads the file the way Alfred does.
  shipped = plist_json(File.join(dir, "info.plist"))
  expected = plist_json(File.join(SNAP, "info.plist"))
  assigned.each { |i| expected["objects"][i]["config"].merge!("hotkey" => 0, "hotmod" => 0, "hotstring" => "") }
  left = assigned_hotkeys(File.join(dir, "info.plist"))
  unless shipped == expected && left.empty?
    puts "info.plist in the zip is not the checked one with its hotkeys cleared" \
         " (#{left.length} hotkeys still assigned)"
    File.delete(tmp)
    exit 1
  end
end

FileUtils.mv(tmp, BUNDLE)
puts "wrote #{BUNDLE} (#{allowed.length} entries, #{File.size(BUNDLE)} bytes)"
