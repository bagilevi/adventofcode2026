require_relative "../init"

module Day8
  class PasswordSearch
    include DebugTracing
    include ActiveModel::Model
    extend Memoist

    attr_accessor :seed
    attr_accessor :password_start
    attr_accessor :password_length

    def password
      extended_seed(password_start + password_length)[(password_start - 1)...(password_start - 1 + password_length)]
    end

    memoize def extended_seed(min_length)
      trace(extended_seed: { min_length: })
      @eseed ||= seed
      @eseed_n ||= 1
      while @eseed.length < min_length
        @eseed = extend_seed(@eseed, @eseed_n)
        @eseed_n += 1
      end
      trace(extended_seed: { min_length:, result: @eseed })
      @eseed
    end

    def extend_seed(s, n)
      (s + s[(n - 1)...(n - 1 + n)].reverse).tap do |result|
        trace(extend_seed: { s:, n:, result: })
      end
    end
  end
end
