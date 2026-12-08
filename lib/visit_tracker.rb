class VisitTracker
  def initialize
    @todo = Set.new
    @done = Set.new
    @deferred = Set.new
  end

  def todo?(x) = @todo.member?(x)
  def done?(x) = @done.member?(x)
  def deferred?(x) = @deferred.member?(x)
  def seen?(x) = todo?(x) || done?(x) || deferred?(x)

  def <<(x)
    return if done?(x) || deferred?(x)
    @todo << x
  end

  def done(x)
    @todo.delete(x)
    @deferred.delete(x)
    @done << x
  end

  def defer(x)
    @todo.delete(x)
    @done.delete(x)
    @deferred << x
  end

  def until_empty
    loop do
      item = @todo.first
      if item.nil?
        break if @deferred.none?
        @todo = @deferred
        @deferred = Set.new
        item = @todo.first
      end
      yield item
    end
  end
end
