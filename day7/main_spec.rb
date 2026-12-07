require_relative "../spec_helper"
require_relative "shovel_search"

describe "Day 7" do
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
    subject(:instance) { ShovelSearch.new(instructions) }

    describe "shovel location" do
      subject(:shovel_coords) { instance.shovel_coords.to_a }
      it { is_expected.to eq [10185, 13797] }
    end
  end

  context "puzzle" do
    subject(:instance) { ShovelSearch.new(manual) }
    let(:manual) { File.read('day7/input') }

    describe "shovel location" do
      subject(:shovel_coords) { instance.shovel_coords.to_a }
      it { is_expected.to eq [14770, 18422] }
    end
  end
end
