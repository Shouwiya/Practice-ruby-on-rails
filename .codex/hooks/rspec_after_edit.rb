require "json"
require "digest"
require "fileutils"
require_relative "../../.agents/skills/verify-fieldnotes/scripts/verify"

module FieldnotesAfterEdit
  ROOT = File.expand_path("../..", __dir__)
  PATTERNS = %w[app/**/*.rb app/views/**/*.erb app/javascript/**/* app/assets/stylesheets/**/*
    spec/**/*.rb spec/fixtures/*.yml db/migrate/*.rb db/schema.rb Gemfile Gemfile.lock .rspec
    config/routes.rb config/application.rb config/environments/test.rb config/initializers/authentication.rb
    config/initializers/uploads.rb .agents/skills/verify-fieldnotes/scripts/*.rb .codex/hooks/*].freeze

  def self.fingerprint
    digest = Digest::SHA256.new
    PATTERNS.flat_map { |pattern| Dir.glob(pattern, base: ROOT) }.uniq.sort.each do |name|
      path = File.join(ROOT, name)
      next unless File.file?(path)
      digest << name << "\0" << File.binread(path) << "\0"
    end
    digest.hexdigest
  end

  def self.call(event, runner: -> { FieldnotesVerification.run("all") })
    kind = event["hook_event_name"]
    return {} unless %w[SessionStart PostToolUse].include?(kind)
    # Store only digests and test counts, never tool input, transcripts or credentials.
    key = Digest::SHA256.hexdigest(event.fetch("session_id", "local-check").to_s)[0, 20]
    directory = File.join(ROOT, "tmp", "agent-checks")
    FileUtils.mkdir_p(directory)
    state_path = File.join(directory, "#{key}.json")
    File.open(File.join(directory, "rspec.lock"), "w") do |lock|
      lock.flock(File::LOCK_EX)
      fingerprint = self.fingerprint
      state = File.exist?(state_path) ? JSON.parse(File.read(state_path)) : {}
      if kind == "SessionStart"
        File.write(state_path, JSON.generate(fingerprint: fingerprint, checked: false)) unless state["fingerprint"] == fingerprint
        return {}
      end
      return {} if state["fingerprint"] == fingerprint
      result = runner.call
      File.write(state_path, JSON.generate(fingerprint: fingerprint, checked: true,
        passed: result[:passed], examples: result[:examples], failures: result[:failures]))
      message = result[:error] || "Fieldnotes RSpec: #{result[:examples]} examples, #{result[:failures]} failures."
      output = { hookSpecificOutput: { hookEventName: "PostToolUse", additionalContext: message } }
      unless result[:passed]
        output[:decision] = "block"
        output[:reason] = "#{message} Review the failing specs before reporting success."
      end
      output
    end
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    puts JSON.generate(FieldnotesAfterEdit.call(JSON.parse($stdin.read)))
  rescue StandardError
    puts JSON.generate(decision: "block", reason: "Fieldnotes hook could not complete verification. Run the verification skill manually and inspect the hook setup.")
    exit 1
  end
end
