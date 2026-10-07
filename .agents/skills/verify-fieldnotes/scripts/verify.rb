require "json"
require "open3"
require "rbconfig"

module FieldnotesVerification
  ROOT = File.expand_path("../../../..", __dir__)
  SCOPES = {
    "all" => ["spec"],
    "models" => ["spec/models"],
    "posts" => ["spec/requests/day5_posts_spec.rb", "spec/requests/posts_formats_spec.rb"]
  }.freeze

  def self.run(scope = "all")
    paths = SCOPES.fetch(scope) { raise ArgumentError, "Choose all, models, or posts" }
    # Resolve Bundler through the current Ruby, not a machine-specific executable path.
    env = { "RAILS_ENV" => "test", "DATABASE_URL" => nil, "DISABLE_SPRING" => "1" }
    output, _errors, status = Open3.capture3(env, RbConfig.ruby, "-S", "bundle", "exec", "rspec",
      *paths, "--format", "json", chdir: ROOT)
    data = JSON.parse(output)
    summary = data.fetch("summary")
    { passed: status.success?, examples: summary.fetch("example_count"),
      failures: summary.fetch("failure_count"), pending: summary.fetch("pending_count"),
      failed_examples: data.fetch("examples").select { |example| example["status"] == "failed" }
        .map { |example| example.fetch("full_description") } }
  rescue JSON::ParserError, KeyError
    { passed: false, error: "RSpec did not produce its JSON report. Check Ruby, Bundler and the test database." }
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    scope = ARGV.find { |argument| argument != "--json" } || "all"
    result = FieldnotesVerification.run(scope)
    if ARGV.include?("--json")
      puts JSON.generate(result)
    else
      puts result[:error] || "#{result[:examples]} examples, #{result[:failures]} failures, #{result[:pending]} pending"
      Array(result[:failed_examples]).each { |name| puts "FAIL: #{name}" }
    end
    exit(result[:passed] ? 0 : 1)
  rescue ArgumentError => error
    warn error.message
    exit 1
  end
end
