require_relative "../spec_helper"
require_relative "shovel_search"

describe Day7::ShovelSearch do
  context "example" do
    let(:instructions) {
      <<~INPUT
        A is at 10606,13707
        B is +17,-161 from A
        C is -91,+60 from D
        E is at 10379,13888
        G is +0,-0 from H
        SHOVEL is between F and C
        F is at 9960,13817
        D is between E and B
      INPUT
    }
    subject(:instance) { described_class.new(instructions) }

    describe "shovel location" do
      subject(:shovel_coords) { instance.shovel_coords.to_a }
      it { is_expected.to eq [10185, 13797] }
    end
  end

  context "when it contains a rectangle with mid-points" do
    # A---B---C  (B between A-C)
    #  \       \
    #  D---E---F  (E between D-F)
    #      |
    #      X
    let(:instructions) {
      <<~INPUT
        B is at 5,1
        B is between A and C
        E is between D and F
        D is +1,+2 from A
        C is -1,-2 from F
      X is +0,+2 from E
      INPUT
    }
    subject(:instance) { described_class.new(instructions) }

    describe "location of X" do
      subject(:x_coords) { instance.coords_of("X").to_a }
      it { is_expected.to eq [6, 5] }
    end
  end

  context "puzzle" do
    subject(:instance) { described_class.new(manual) }
    let(:manual) { File.read('day7/input') }

    describe "shovel location" do
      subject(:shovel_coords) { instance.shovel_coords.to_a }
      it { is_expected.to eq [14770, 18422] }
    end

    describe "location of X" do
      subject(:x_coords) { instance.coords_of("X").to_a }
      fit { is_expected.to eq [14770, 18422] }
    end
  end
end
