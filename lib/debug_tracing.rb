module DebugTracing
  DEBUG = ENV["DEBUG"].in?(["1", "yes", "on"])

  def trace(*v) = (p(*v) if DEBUG)
end
