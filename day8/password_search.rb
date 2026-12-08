require_relative "../init"

module Day8
  class PasswordSearch
    include DebugTracing
    include ActiveModel::Model
    extend Memoist

    attr_accessor :seed
    attr_accessor :password_start
    attr_accessor :password_length

    def pstart = password_start - 1
    def plen = password_length
    def pend = pstart + plen - 1

    def slen = seed.length

    def password
      # Solition Overview (takes around a minute for the puzzle input):
      #
      # - create an array of password indexes
      # - compute the approx. number of steps needed -> n
      # - iterate over the seed-expansion-steps backwards by decrementing n
      # - reduce the password indexes to the precedings step's indexes
      # - continue until we arrive at indexes that point to the seed

      pindexes = (pstart..pend).to_a
      trace(pindexes:, pstart:, pend:, plen:)

      n = steps_needed + 1

      while n >= 1 do
        n -= 1
        trace_puts('--------------------------------------------')
        trace(n:)
        slen_n = slen_after(n)
        slice_max_index = slen_n - 1

        prev_n = n - 1
        slen_prev_n = slen_n - n
        slice_min_index = slen_prev_n

        trace(step: { n:, slen_n:, prev_n:, slen_prev_n:, slice_min_index:, slice_max_index: })

        pindexes.each_with_index do |index, i|
          trace(index:, i:)
          # Ensure index is in range of the current slice
          if index < slice_min_index
            trace(too_small: { index:, slice_min_index: })
            next
          end
          if index > slice_max_index
            trace(too_big: { index:, slice_max_index: })
            raise "index to high"
          end


          index_in_slice = index - slice_min_index
          trace(index_in_slice:)

          # Reduce index
          pindexes[i] = reduced_index = 2 * (n - 1) - index_in_slice
          trace(reduce: { index:, reduced_index: })
        end
      end

      trace(pindexes:)
      pass = pindexes.map { |index| seed[index] }.join
      trace(pass:)

      return pass

      extended_seed(pstart + plen)[(pstart - 1)...(pstart - 1 + plen)]
    end

    memoize def steps_needed
      return 0 if min_s_len <= seed.length
      Math.sqrt((min_s_len - seed.length) * 2).ceil
    end

    def slen_after(n)
      slen + n * (n + 1) / 2
    end

    # Minimum length needed for getting the password
    def min_s_len
      pstart + plen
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
