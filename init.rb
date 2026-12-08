require 'bundler/setup'

require 'zeitwerk'
loader = Zeitwerk::Loader.new
loader.push_dir('.')
loader.push_dir('lib')
loader.setup

require "active_support"
require "active_support/core_ext"
require "active_model"
require "memoist"
