module DebugTracing
  DEBUG = ENV["DEBUG"].in?(["1", "yes", "on"])

  def trace(*v)
    return unless DEBUG
    p(*v)
    sleep $trace_delay if $trace_delay
  end

  def trace_puts(*v)
    return unless DEBUG
    puts(*v)
    sleep $trace_delay if $trace_delay
  end
end
