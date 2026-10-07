require "rails_helper"
require "tmpdir"
require Rails.root.join(".codex/hooks/rspec_after_edit")

RSpec.describe FieldnotesAfterEdit do
  around do |example|
    Dir.mktmpdir("hook-check", Rails.root.join("tmp")) do |directory|
      RSpec::Mocks.with_temporary_scope do
        stub_const("FieldnotesAfterEdit::ROOT", directory)
        FileUtils.mkdir_p(File.join(directory, "app"))
        File.write(File.join(directory, "app", "sample.rb"), "original")
        example.run
      end
    end
  end

  let(:start_event) { { "hook_event_name" => "SessionStart", "session_id" => "hook-test" } }
  let(:tool_event) { start_event.merge("hook_event_name" => "PostToolUse") }

  it "records the initial state and skips unchanged read-only tools" do
    runner = -> { raise "Tests should not run for unchanged files" }
    described_class.call(start_event, runner: runner)
    expect(described_class.call(tool_event, runner: runner)).to eq({})
  end

  it "runs verification after a source edit, then skips repeated unchanged events" do
    calls = 0
    runner = -> { calls += 1; { passed: true, examples: 3, failures: 0 } }
    described_class.call(start_event, runner: runner)
    File.write(File.join(described_class::ROOT, "app/sample.rb"), "changed")
    result = described_class.call(tool_event, runner: runner)
    expect(result.fetch(:hookSpecificOutput).fetch(:additionalContext)).to include("3 examples, 0 failures")
    expect(described_class.call(tool_event, runner: runner)).to eq({})
    expect(calls).to eq(1)
  end

  it "returns blocking feedback when the verification fails" do
    result = described_class.call(tool_event, runner: -> { { passed: false, examples: 3, failures: 1 } })
    expect(result.fetch(:decision)).to eq("block")
    expect(result.fetch(:reason)).to include("1 failures")
  end

  it "detects deleted source files" do
    described_class.call(start_event)
    File.delete(File.join(described_class::ROOT, "app/sample.rb"))
    result = described_class.call(tool_event, runner: -> { { passed: true, examples: 2, failures: 0 } })
    expect(result).to have_key(:hookSpecificOutput)
  end
end
