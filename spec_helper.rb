require "rspec"
require "active_support"
require "active_support/core_ext"

RSpec.configure do |c|
  c.filter_run_when_matching :focus
end
