module Day7
  class ShovelSearch
    class CoordsWithVars
      class << self
        def next_var
          @next_var = @next_var.nil? ? "a" : (@next_var.ord + 1).chr
        end
      end

      def initialize(coords, vars = {})
        @coords = coords
        @vars = vars
      end

      attr_reader :coords, :vars

      def add_var(var, amount)
        self.class.new(
          coords,
          { **vars, var => (vars[var] || 0) + amount }
        )
      end

      def inspect = "(#{coords},#{vars})"
      def to_s = inspect

      def ==(other)
        hash == other.hash
      end
      alias_method :eql?, :==

      def hash
        [self.class, coords, vars].hash
      end

      def shift_by(other)
        self.class.new(
          Coords.new(coords.x + other.x, coords.y + other.y),
          vars,
        )
      end

      def halfway_to(other)
        self.class.new(
          coords.halfway_to(other.coords),
          self.class.sum_vars(vars, other.vars)
        )
      end

      def self.sum_vars(vars1, vars2)
        vars = vars1.clone
        vars2.each do |v, a|
          vars[v] = (vars[v] || 0) + a
        end
        vars.delete_if { |_, x| x.zero? }
        vars
      end

      def rename_variable!(v1, v2, factor)
        @vars = @vars.map { |v, amount|
          if v == v1
            [v2, amount * factor]
          else
            [v, amount]
          end
        }.to_h
      end

    end
  end
end
