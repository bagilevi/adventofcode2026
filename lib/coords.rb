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

  def -@
    Coords.new(-x, -y)
  end

  def shift_by(coords)
    Coords.new(x + coords.x, y + coords.y)
  end

  def halfway_to(other)
    self.class.new(
      int_halfway_between(x, other.x),
      int_halfway_between(y, other.y),
    )
  end

  def int_halfway_between(a, b)
    raise "Result of division is not an integer" if (a + b).odd?
    (a + b) / 2
  end
end
