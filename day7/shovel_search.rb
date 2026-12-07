require_relative "../lib/debug_tracing"
require "memoist"

class ShovelSearch
  include DebugTracing
  extend Memoist

  SHOVEL = "SHOVEL".freeze

  def initialize(instructions)
    import_instructions(instructions)
  end

  memoize def instructions = {}

  # --- Parsing ---

  def import_instructions(instructions)
    instructions.strip.split("\n").each do |line|
      import_instruction(line)
    end
    trace(instructions:)
  end

  def import_instruction(line)
    if line =~ /\A([A-Z]+) is at (\d+),(\d+)\Z/
      loc, x, y = $1, $2, $3
      x = x.to_i
      y = y.to_i
      instructions[loc] = AbsoluteInstruction.new(Coords.new(x, y))
    elsif line =~ /\A([A-Z]+) is ([\+\-]\d+),([\+\-]\d+) from ([A-Z]+)\Z/
      loc, x, y, ref_loc = $1, $2, $3, $4
      x = x.to_i
      y = y.to_i 
      instructions[loc] = RelativeInstruction.new(Coords.new(x, y), ref_loc)
    elsif line =~ /\A([A-Z]+) is between ([A-Z]+) and ([A-Z]+)\Z/
      loc, loc_a, loc_b = $1, $2, $3
      instructions[loc] = BetweenInstruction.new(loc_a, loc_b)
    end
  end

  # --- Main ---

  def shovel_coords
    coords_of(SHOVEL)
  end

  def coords_of(loc)
    instruction = instructions.fetch(loc)
    instruction.find(method(:coords_of))
  end

  # --- Instructions ---

  AbsoluteInstruction = Struct.new(:coords)
  AbsoluteInstruction.class_eval do
    def inspect = "(#{coords})"

    def find(_coords_of)
      coords
    end
  end

  RelativeInstruction = Struct.new(:coords, :ref_loc)
  RelativeInstruction.class_eval do
    def inspect = "(#{coords} from #{ref_loc})"

    def find(coords_of)
      ref_coords = coords_of.(ref_loc)
      Coords.new(coords.x + ref_coords.x, coords.y + ref_coords.y)
    end
  end

  BetweenInstruction = Struct.new(:loc_a, :loc_b)
  BetweenInstruction.class_eval do
    def inspect = "(between #{loc_a}-#{loc_b})"

    def find(coords_of)
      coords_a = coords_of.(loc_a)
      coords_b = coords_of.(loc_b)

      Coords.new(
        halfway_between(coords_a.x, coords_b.x),
        halfway_between(coords_a.y, coords_b.y),
      )
    end

    def halfway_between(x, y)
      raise "Result of division is not an integer" if (x + y).odd?
      (x + y) / 2
    end
  end


  # --- Coords ---

  class Coords
    def initialize(x, y)
      @x, @y = x, y
    end

    attr_reader :x, :y

    def inspect = "(#{x},#{y})"
    def to_s = inspect

    def ==(other)
      hash == other.hash 
    end
    alias_method :eql?, :==

    def hash
      [self.class, x, y].hash
    end

    def to_a
      [x, y]
    end
  end

  class SearchTracker
    def initialize
      @todo = Set.new
      @done = Set.new
    end

    def todo?(x) = @todo.member?(x)
    def done?(x) = @done.member?(x)
    def seen?(x) = todo?(x) || done?(x)

    def <<(x)
      return if done?(x)
      @todo << x
    end

    def done(x)
      @todo.delete(x)
      @done << x
    end

    def until_empty
      loop do
        item = @todo.first
        break if item.nil?
        yield item
      end
    end
  end
end

