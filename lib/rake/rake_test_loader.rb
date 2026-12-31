# frozen_string_literal: true

require_relative "file_list"

# Load the test files from the command line.
next_is_name_filter = false
argv = ARGV.select do |argument|
  if next_is_name_filter
    next_is_name_filter = false
    next true
  end

  case argument
  when "-n", "--name"
    next_is_name_filter = true
  when /^-/ then
    argument
  when /\*/ then
    Rake::FileList[argument].to_a.each do |file|
      require File.expand_path file
    end

    false
  else
    path = File.expand_path argument

    abort "\nFile does not exist: #{path}\n\n" unless File.exist?(path)

    require path

    false
  end
end

ARGV.replace argv
