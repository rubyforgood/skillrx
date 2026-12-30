require "spec_helper"
require "fileutils"
require "json"
require "open3"
require "tmpdir"

RSpec.describe "bin/docker-entrypoint" do
  root = File.expand_path("../..", __dir__)

  # Runs the real entrypoint in a directory where bin/rails and bin/thrust only print their arguments.
  define_method(:run_entrypoint) do |*command|
    Dir.mktmpdir do |dir|
      FileUtils.mkdir(File.join(dir, "bin"))
      %w[rails thrust].each do |name|
        path = File.join(dir, "bin", name)
        File.write(path, "#!/bin/bash\necho \"#{name} $*\"\n")
        FileUtils.chmod(0o755, path)
      end

      output, status = Open3.capture2e({ "LD_PRELOAD" => "" }, "bash", File.join(root, "bin/docker-entrypoint"), *command, chdir: dir)
      raise output unless status.success?

      output.lines(chomp: true)
    end
  end

  it "prepares the database before starting the Dockerfile's server command" do
    command = JSON.parse(File.read(File.join(root, "Dockerfile"))[/^CMD (\[.*\])$/, 1])

    expect(run_entrypoint(*command)).to eq([ "rails db:prepare", "thrust #{command.drop(1).join(" ")}" ])
  end

  it "does not touch the database for other commands" do
    expect(run_entrypoint("./bin/rails", "console")).to eq([ "rails console" ])
  end
end
