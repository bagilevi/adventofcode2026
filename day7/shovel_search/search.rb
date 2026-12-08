module Day7
  class ShovelSearch
    class Search
      include DebugTracing

      def initialize
        @visits = VisitTracker.new

        # Map of locations to coordinates relative to the searched location.
        # Example:
        # "X" => CoordsWithVars{
        #   coords: (0, 0),
        #   vars: {
        #     a: -1 # var a is applied with a negative sign
        #   }
        # }
        @rel_coords = {}
      end

      attr_accessor :visits, :rel_coords

      def set_rel_coords(loc, rc)
        trace(set_rel_coords: { loc:, rc: })
        rc = resolve_mismatch(@rel_coords[loc], rc)
        @rel_coords[loc] = rc
      end

      def resolve_mismatch(existing_rc, new_rc)
        return new_rc if existing_rc.blank? || existing_rc == new_rc

        if existing_rc.coords == new_rc.coords
          vars1 = existing_rc.vars
          vars2 = new_rc.vars
          if vars1.size == 1 && vars2.size == 1 && vars1.values.first.abs == vars2.values.first.abs
            factor = vars1.values.first / vars2.values.first # -1 or 1

            v1 = vars1.keys.first
            v2 = vars2.keys.first

            rename_variable(v2, v1, factor)
            new_rc.rename_variable!(v2, v1, factor)
            return new_rc
          end
        end

        raise "Location #{loc} already has different rel-coords: #{@rel_coords[loc]}, tried to set to #{rc}"
      end

      def rename_variable(v1, v2, factor)
        @rel_coords.values.each do |rc|
          rc.rename_variable!(v1, v2, factor)
        end
      end
    end
  end
end

=begin

A---B---C  (B between A-C)
 \       \
 D---E---F  (E between D-F)
     |
     X

B is at 5,1
B is between A and C
E is between D and F
D is +1,+2 from A
C is -1,-2 from F
X is +0,+2 from E

start                 =>  X => 0,0
X is +0,+2 from E     =>  E => 0,-2
E is between D and F  =>  D => 0,-2  +a
                          F => 0,-2  -a
D is +1,+2 from A     =>  A => -1,-4  +a
C is -1,-2 from F     =>  C => -1,-4   -a
B is between A and C  =>  B => -1,-4  (+a,-a cancels out)
B is at 5,1           =>  actual X: 6,5

=end
