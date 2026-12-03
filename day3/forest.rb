class Forest
  TREE = '#'.freeze

  def initialize(input)
    @map = input.strip.split("\n")
    @width = @map.map(&:length).max
    @height = @map.length
  end

  def [](x, y)
    return nil if x >= @width || y >= @height
    @map[y][x]
  end

  def tree?(x, y)
    self[x, y] == TREE
  end

  def square_count(allow_rotation: false)
    to_enum(:each_pos).sum do |x, y|
      square_count_starting_at(x, y, allow_rotation:)
    end
  end

  def rotated_square_count
    square_count(allow_rotation: true)
  end

  def square_count_starting_at(x1, y1, allow_rotation:)
    return 0 unless tree?(x1, y1)

    ((x1 + 1)..(@width - 1)).sum do |x2|
      x_dist = x2 - x1

      y_range = allow_rotation ? x1 : 0

      (y1..(y1 + y_range)).sum do |y2|
        y_dist = y2 - y1

        square?(x1, y1, x_dist, y_dist) ? 1 : 0
      end
    end
  end

  def square?(x, y, x_dist, y_dist)
    # second point clockwise
    x += x_dist
    y += y_dist
    return false unless tree?(x, y)

    # third point
    x -= y_dist
    y += x_dist
    return false unless tree?(x, y)

    # fourth point
    x -= x_dist
    y -= y_dist
    return false unless tree?(x, y)

    true
  end

  def each_pos
    @width.times do |x|
      @height.times do |y|
        yield x, y
      end
    end
  end
end
