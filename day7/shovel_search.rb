require_relative "../init"

module Day7
  class ShovelSearch
    include DebugTracing
    extend Memoist

    SHOVEL = "SHOVEL".freeze

    def initialize(input)
      import_instructions(input)
    end

    memoize def instructions = Hash.new([])

    # --- Parsing ---

    def import_instructions(input)
      input.strip.split("\n").each do |line|
        import_instruction(line)
      end
      # trace(instructions:)
    end

    def import_instruction(line)
      trace(import_instruction: { line: })
      if line =~ /\A([A-Z]+) is at (\d+),(\d+)\Z/
        loc, x, y = $1, $2, $3
        x = x.to_i
        y = y.to_i
        add_instruction(loc, AbsoluteInstruction.new(Coords.new(x, y)))
      elsif line =~ /\A([A-Z]+) is ([\+\-]\d+),([\+\-]\d+) from ([A-Z]+)\Z/
        loc, x, y, ref_loc = $1, $2, $3, $4
        x = x.to_i
        y = y.to_i
        add_instruction(loc, RelativeInstruction.new(Coords.new(x, y), ref_loc))
        add_instruction(ref_loc, RelativeInstruction.new(Coords.new(-x, -y), loc))
      elsif line =~ /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\Z/
        loc, loc_a, loc_b = $1, $2, $3
        add_instruction(loc, BetweenInstruction.new(loc_a, loc_b))
        add_instruction(loc_a, TwiceInstruction.new(loc_b, loc))
        add_instruction(loc_b, TwiceInstruction.new(loc_a, loc))
      end
    end

    def add_instruction(loc, instruction)
      trace(add_instruction: { loc:, instruction: })
      instructions[loc] += [instruction]
    end

    # --- Main ---

    def shovel_coords
      coords_of(SHOVEL)
    end

    def coords_of(loc, trail: [], search: nil)
      # $trace_delay = 0.01
      trace_puts("====================")
      trace(coords_of: { trail:, loc:, })

      if search.nil?
        # Start of the search
        search = Search.new

        # We pretend the coordinates of X is zero,
        # we walk along the graph, setting coordinates relative to X,
        # and if we find absolute coordinates, we calculate the X coordinates
        # as the difference between the absolute and X-relative coordinates.
        search.rel_coords[loc] = CoordsWithVars.new(Coords.new(0, 0))
        search.visits << loc
      end

      search.visits.until_empty do |loc|
        trace_puts("--------------")
        trace(search:)
        result, params = search_loc(loc, search)
        if result == :done
          return params
        end
      end
    end

    def search_loc(loc, search)
      candidate_instructions = instructions.fetch(loc)

      trace(candidate_instructions:)

      defer = false

      candidate_instructions.each_with_index do |instruction, index|
        trace_puts("---")
        trace(coords_of: { loc:, index:, instruction: })

        result, params = instruction.search_loc(loc, search)
        trace(instr_search_loc_result: { result:, params: })

        if result == :done
          return [result, params]
        end

        defer = true if result == :item_defer
      end

      # if defer
      #   search.visits.defer(loc)
      # else
        search.visits.done(loc)
      # end
    end

    # --- Instructions ---

    AbsoluteInstruction = Struct.new(:coords)
    AbsoluteInstruction.class_eval do
      include DebugTracing
      def inspect = "(#{coords})"

      def find_coords(coords_of, trail:)
        coords
      end

      def search_loc(loc, search)
        rel_coords = search.rel_coords[loc]
        if rel_coords.present? && rel_coords.vars.empty?
          trace(done: { loc:, coords:, rel_coords:})
          absolute_coords_of_origin = coords.shift_by(-rel_coords.coords)
          return [:done, absolute_coords_of_origin]
        end
        :item_defer
      end
    end

    RelativeInstruction = Struct.new(:coords, :ref_loc)
    RelativeInstruction.class_eval do
      include DebugTracing
      def inspect = "(#{coords} from #{ref_loc})"

      def find_coords(coords_of, trail:)
        ref_coords = coords_of.(ref_loc, trail:)
        return if ref_coords.nil?

        Coords.new(coords.x + ref_coords.x, coords.y + ref_coords.y)
      end

      def search_loc(loc, search)
        new_rel_coords = search.rel_coords[loc].shift_by(-coords)
        search.set_rel_coords(ref_loc, new_rel_coords)
        search.visits << ref_loc
        :item_done
      end
    end

    # The location is halfway between A and B
    BetweenInstruction = Struct.new(:loc_a, :loc_b)
    BetweenInstruction.class_eval do
      def inspect = "(between #{loc_a}-#{loc_b})"

      def find_coords(coords_of, trail:)
        coords_a = coords_of.(loc_a, trail:)
        return if coords_a.nil?

        coords_b = coords_of.(loc_b, trail:)
        return if coords_b.nil?

        Coords.new(
          int_halfway_between(coords_a.x, coords_b.x),
          int_halfway_between(coords_a.y, coords_b.y),
        )
      end

      def int_halfway_between(a, b)
        raise "Result of division is not an integer" if (a + b).odd?
        (a + b) / 2
      end

      def search_loc(loc, search)
        var = CoordsWithVars.next_var

        search.set_rel_coords(loc_a, search.rel_coords[loc].add_var(var, 1))
        search.set_rel_coords(loc_b, search.rel_coords[loc].add_var(var, -1))

        search.visits << loc_a
        search.visits << loc_b

        :item_done
      end
    end

    # The location is twice as far from A, then B is from A, on the same line.
    # B is halfway between A and loc.
    TwiceInstruction = Struct.new(:loc_a, :loc_b)
    TwiceInstruction.class_eval do
      def inspect = "(twice #{loc_a}-#{loc_b})" 

      def find_coords(coords_of, trail:)
        coords_a = coords_of.(loc_a, trail:)
        return if coords_a.nil?

        coords_b = coords_of.(loc_b, trail:)
        return if coords_b.nil?

        Coords.new(
          twice(coords_a.x, coords_b.x),
          twice(coords_a.y, coords_b.y),
        )
      end

      def twice(a, b)
        a + (b - a) * 2
      end

      def search_loc(loc, search)
        # Do we have the rel-coords for the opposite location?
        if (opposite_rel_coords = search.rel_coords[loc_a]).present?
          rel_coords = search.rel_coords[loc]
          search.set_rel_coords(loc_b, rel_coords.halfway_to(opposite_rel_coords))
          search.visits << loc_b
          return :item_done
          e
        end

        :item_defer
      end
    end
  end
end
