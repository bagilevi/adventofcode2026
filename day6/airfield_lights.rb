require_relative "../lib/debug_tracing"
require "memoist"

# Naming conventions:
# - a/b = source/target light number
# - bs = list of target numbers
#
class AirfieldLights
  include DebugTracing
  extend Memoist

  def initialize(manual)
    # Using arrays and not sets because we need to depend on consistent ordering in our searching algorithm
    @conn = Hash.new { [] }
    import_manual(manual)

    @size = Math.sqrt(@conn.count)
    raise "Not a square" unless @size.remainder(1) < 0.0001
    @size = @size.round
    trace({ size: @size })

    # trace(map: @conn)
  end

  # --- Parsing ---

  def import_manual(manual)
    manual.strip.split("\n").each do |line|
      a, bs = parse_line(line)
      bs.each do |b|
        connect(a, b)
      end
    end
  end

  def parse_line(line)
    a, bs = line.strip.split("-")
    [
      a.to_i,
      bs.split(",").map(&:to_i),
    ]
  end

  def connect(a, b)
    @conn[a] += [b]
    @conn[b] += [a]
  end

  memoize def grid = Grid.new

  # --- Main ---

  def middle_num
    # Strategy:
    # - 1. Find a corner (a light with only 2 neighbours)
    # - 2. Find 2 neighbours that share another neighbour - this will be diagonally from the current one
    # - 3. Arrange the 2 neighbours correctly on the grid, one to the right, the other one to the left
    # - 4. Continue until we reach half of the width of the square - that should be the middle

    # 1. Find a corner (a light with only 2 neighbours)
    a = find_corner
    trace(corner: { a:, bs: @conn[a] })

    steps_left = @size / 2 # if square width = 3 => steps 1

    trail = [a]

    pos = Pos.new(0, 0)
    grid[pos] = a
    grid[pos.right] = @conn[a][0]
    grid[pos.down] = @conn[a][1]
    trace_puts(grid.to_s)

    while steps_left > 0
      # 2. Find 2 neighbours that share another neighbour - this will be diagonally from the current one
      neighbours = common_neighbours(grid[pos.right], grid[pos.down], other_than: [grid[pos]])
      trace(neighbours:)

      raise "Expected exactly one neighbour, found: #{neighbours.inspect}" if neighbours.count != 1
      a = neighbours.first

      trace(found_diagonal_neigbour: { a:, bs: @conn[a] })

      pos = pos.right.down

      grid[pos] = a

      # 3. Arrange the 2 neighbours correctly on the grid, one to the right, the other one to the left
      new_neighbours = (@conn[a].to_set - [grid[pos.up], grid[pos.left]]).to_a
      trace(new_neighbours:)
      raise "Expected 2 new neighbours, found #{new_neighbours.count}: #{new_neighbours.inspect}" if new_neighbours.count != 2

      new_neighbours.each do |new_neighbour|
        if common_neighbours?(new_neighbour, grid[pos.up], other_than: [a])
          grid[pos.right] = new_neighbour
        elsif common_neighbours?(new_neighbour, grid[pos.left], other_than: [a])
          grid[pos.down] = new_neighbour
        else
          raise "No common neighbour found for new neighbour #{new_neighbour}"
        end
      end

      trace_puts(grid.to_s)

      trail << a

      trace(trail:)
      steps_left -= 1
    end

    trail.last
  end

  def find_corner
    @conn.find { |a, bs| bs.count == 2 }[0]
  end

  def common_neighbours(a, b, other_than: [])
    (@conn[a].intersection(@conn[b]) - other_than).tap { |result|
      trace(common_neighbours: { a => @conn[a], b => @conn[b], other_than:, result: })
    }
  end

  def common_neighbours?(a, b, other_than: [])
    common_neighbours(a, b, other_than:).any?
  end

  class Grid
    def initialize
      @a = []
      @w = 0
      @h = 0
      @max_digits = 0
    end

    def set(x, y, val)
      @a[x] ||= []
      @a[x][y] = val
      @w = [@w, x + 1].max
      @h = [@h, y + 1].max
      @max_digits = [@max_digits, val.to_s.length].max
    end

    def []=(pos, val)
      set(pos.x, pos.y, val)
    end

    def [](pos)
      @a[pos.x][pos.y]
    end

    def to_s
      sep = "-" * (@w * @max_digits + (@w-1) * 1)
      body = @h.times.map { |y|
        @w.times.map { |x|
          @a[x][y].to_s.rjust(@max_digits)
        }.join(' ')
      }.join("\n")
      [sep, body, sep].join("\n")
    end
  end

  class Pos
    def initialize(x, y)
      @x, @y = x, y
    end

    attr_reader :x, :y

    def up = Pos.new(x, y-1)
    def right = Pos.new(x+1, y)
    def down = Pos.new(x, y+1)
    def left = Pos.new(x-1, y)

    def inspect = "(#{x},#{y})"
  end
end

