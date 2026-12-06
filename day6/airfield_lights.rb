require_relative "../lib/debug_tracing"
require "memoist"

# Naming conventions:
# - a/b = source/target light number
# - bs = list of target numbers
#
class AirfieldLights
  include DebugTracing
  extend Memoist

  def initialize(manual, known_positions: nil)
    # Using arrays and not sets because we need to depend on consistent ordering in our searching algorithm
    @conn = Hash.new { [] }
    import_manual(manual)

    @size = Math.sqrt(@conn.count)
    raise "Not a square" unless @size.remainder(1) < 0.0001
    @size = @size.round
    trace({ size: @size })

    @known_positions = known_positions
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

  memoize def grid = Grid.new(@size)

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

  def fill_grid
    a = find_corner
    trace(corner: { a:, bs: @conn[a] })

    pos = Pos.new(0, 0)
    grid[pos] = a

    grid.size.times do |y|
      grid.size.times do |x|
        # trace(x:, y:)
        next if x == 0 && y == 0 # already set

        pos = Pos.new(x, y)

        case
        when y == 0
          # Top row:
          # - take the left neighbour's unplaced neighbours
          # - there should be 2 because we process left neighbours first
          # - take the one that has fewer neighbours, which means it's on the top edge
          candidates = unplaced_neighbours_from(pos.left, expect_count: [1, 2])
          # trace(candidates:)
          b = candidates.min_by(&method(:neighbour_count))
          grid[pos] = b
        when x == 0
          # Left column:
          # - take the top neighbour's unplaced neighbours
          # - there should be 1 because we process left neighbours first
          # - take the one that has fewer neighbours, which means it's on the top edge
          candidates = unplaced_neighbours_from(pos.up, expect_count: [1, 2])
          # trace(candidates:)
          b = candidates.min_by(&method(:neighbour_count))
          grid[pos] = b
        else
          # Other
          # - take the top and left neighbours' unplaced neighbors
          # - find the common neighbours of those
          # - there should be 1
          candidates1 = unplaced_neighbours_from(pos.left, expect_count: [1, 2])
          candidates2 = unplaced_neighbours_from(pos.up, expect_count: [1, 2])
          # trace(candidates1:, candidates2:)
          intersection = candidates1.intersection(candidates2)
          # trace(intersection:)
          raise "expected 1 intersecting item, got #{intersection.count}" if intersection.count != 1
          b = intersection.first
          grid[pos] = b
        end

        # trace(set: { pos:, b: })
        # trace_puts(grid.to_s)
      end
    end

    trace_puts(grid.to_s)

    @grid_filled = true
  end

  def neighbours_of(a)  
    @conn[a]#.tap { |result| trace(neighbours_of: { a:, result: }) }
  end

  def neighbour_count(a)
    neighbours_of(a).count
  end

  def neighbours_from(pos)
    neighbours_of(grid[pos])#.tap { |result| trace(neighbours_from: { pos:, result: }) }
  end

  def unplaced_neighbours_from(pos, expect_count: nil)
    results = neighbours_from(pos).reject { |b| grid.has_pos_of?(b) }

    #trace(unplaced_neighbours_from: { pos:, results: })

    if expect_count.present?
      raise "expected count of #{expect_count.inspect}, got #{results.count}" unless results.count.in?(expect_count)
    end

    results
  end

  def pos_of(a)
    fill_grid unless @grid_filled

    transform_pos(grid.pos_of(a))
  end

  def transform_pos(pos)
    x, y = pos.x, pos.y
    x, y = transformer.swap ? [y, x] : [x, y]

    Pos.new(
      transformer.x_sign * x + transformer.x_offset,
      transformer.y_sign * y + transformer.y_offset,
    )
  end

  Transformer = Data.define(:swap, :x_sign, :y_sign, :x_offset, :y_offset)

  memoize def transformer
    # return Transformer.new(true, -1, -1, 60, 66)

    known_positions = @known_positions.map { |a, (x, y)| [a, Pos.new(x, y)] }.to_h

    trace(transformer: { known_positions: })

    # Function to calculate actual pos from internal pos
    # x = x_sign * (x or y) + x_offset
    # y = y_sign * (y or x) + y_offset
    # Try all possible x_sign, y_sign, and swap, and calculate offset

    [true, false].each do |swap|
      [1, -1].each do |x_sign|
        [1, -1].each do |y_sign|
          trace('---')
          trace(swap:, x_sign:, y_sign:)
          x_offset, y_offset = nil, nil

          all_match = known_positions.all? do |a, k_pos| # 47,30
            pos = grid.pos_of(a) # => 36,13
            trace(a:, k_pos:, pos:)

            x_swapped = swap ? pos.y : pos.x # 13
            y_swapped = swap ? pos.x : pos.y # 36
            trace(x_swapped:, y_swapped:)

            if x_offset.nil?
              # Set the value from the first known position
              x_offset = k_pos.x - x_sign * x_swapped # 47 - (-1)*13 = 60
              y_offset = k_pos.y - y_sign * y_swapped # 30 - (-1)*36 = 66
              trace(x_offset:, y_offset:, result: true)
              true
            else
              # Return true from block if this item works
              new_x_offset = k_pos.x - x_sign * x_swapped
              new_y_offset = k_pos.y - y_sign * y_swapped
              (new_x_offset == x_offset && new_y_offset == y_offset).tap do |result|
                trace(x_offset:, y_offset:, new_x_offset:, new_y_offset:, result:)
              end
            end
          end

          trace(swap:, x_sign:, y_sign:, all_match:)
          if all_match
            return Transformer.new(swap, x_sign, y_sign, x_offset, y_offset)
          end
        end
      end
    end

    raise "Could not determine transformer"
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
    def initialize(size)
      @size = size
      @a = size.times.map { size.times.map { nil }}
      @w = size
      @h = size
      @max_digits = 0
      @positions = {}
    end

    attr_reader :size

    def valid_pos?(pos)
      x, y = pos.x, pos.y
      x >= 0 && x < @w && y >= 0 && y < @h
    end

    def []=(pos, val)
      return ArgumentError, "invalid pos #{pos}" unless valid_pos?(pos)
      x, y = pos.x, pos.y
      @a[x] ||= []
      @a[x][y] = val
      @w = [@w, x + 1].max
      @h = [@h, y + 1].max
      @max_digits = [@max_digits, val.to_s.length].max
      @positions[val] = pos
    end

    def [](pos)
      return ArgumentError, "invalid pos #{pos}" unless valid_pos?(pos)
      @a.dig(pos.x, pos.y)
    end

    def pos_of(val)
      @positions[val]
    end

    def has_pos_of?(val)
      @positions.key?(val)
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

    def all_directions = [up, right, down, left]

    def inspect = "(#{x},#{y})"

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

