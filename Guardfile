guard :rspec, cmd: "bundle exec rspec", spec_paths: Dir["day*"] do
  watch(%r{^(.+)_spec\.rb$})
  watch(%r{^(day\d+)/(.+)\.rb$}) { |m| "#{m[1]}/main_spec.rb" }
end
