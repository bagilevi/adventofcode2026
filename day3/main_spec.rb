require_relative "../spec_helper"
require_relative "forest"

describe "Day 3" do
  describe "square counting" do
    subject(:output) { Forest.new(input).square_count }

    context "example 1" do
      let(:input) {
        <<~END
        #...#
        .....
        .....
        .....
        #...#
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 2" do
      let(:input) {
        <<~END
        .#..#
        .....
        .....
        .#..#
        .....
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 3" do
      let(:input) {
        <<~END
        .....
        .....
        .##..
        .##..
        .....
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 4" do
      let(:input) {
        <<~END
        #.###
        .##.#
        ##.##
        .#.#.
        .##.#
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 5" do
      let(:input) {
        <<~END
        #..#
        .##.
        .##.
        #..#
        END
      }
      it { is_expected.to eq 2 }
    end

    context "example 6" do
      let(:input) {
        <<~END
        #...#
        .....
        ..#.#
        .....
        #.#.#
        END
      }
      it { is_expected.to eq 2 }
    end

    context "example 7" do
      let(:input) {
        <<~END
        #...#..
        .......
        ..#...#
        .......
        #...#..
        .......
        ..#...#
        END
      }
      it { is_expected.to eq 2 }
    end

    context "example 8" do
      let(:input) {
        <<~END
        .##..
        .##.#
        .....
        #.##.
        ..##.
        END
      }
      it { is_expected.to eq 2 }
    end

    context "example 9" do
      let(:input) {
        <<~END
        #.#.#
        .....
        #.#.#
        .....
        #.#.#
        END
      }
      it { is_expected.to eq 5 }
    end

    context "example 10" do
      let(:input) {
        <<~END
        #####
        #####
        #####
        #####
        #####
        END
      }
      it { is_expected.to eq 30 }
    end

    context "input" do
      let(:input) {
        File.read("day3/input").strip }
      it { is_expected.to eq 279 }
    end
  end

  describe "square counting allowing for rotation" do
    let(:forest) { Forest.new(input) }
    subject(:output) { forest.rotated_square_count }

    context "example 1" do
      let(:input) {
        <<~END
        #...#
        .....
        .....
        .....
        #...#
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 2" do
      let(:input) {
        <<~END
        .#...
        ....#
        .....
        #....
        ...#.
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 3" do
      let(:input) {
        <<~END
        ..#..
        .....
        #...#
        .....
        ..#..
        END
      }
      it { is_expected.to eq 1 }
    end

    context "example 4" do
      let(:input) {
        <<~END
        ....#..
        .......
        #......
        .......
        ......#
        .......
        ..#....
        END
      }

      it "has a square (4,0) with an offset of (2,4)" do
        expect(forest.square?(4, 0, 2, 4)).to eq true
        expect(forest.square_count_starting_at(4, 0, allow_rotation: true)).to eq 1
      end

      it { is_expected.to eq 1 }
    end

    context "example 5" do
      let(:input) {
        <<~END
        #..#..#
        .......
        .......
        #..#..#
        .......
        .......
        #..#..#
        END
      }
      it { is_expected.to eq 6 }
    end

    context "example 6" do
      let(:input) {
        <<~END
        ..#....
        ....#..
        .#....#
        ...#...
        #....#.
        ..#....
        ....#..
        END
      }
      it { is_expected.to eq 6 }
    end

    context "example 7" do
      let(:input) {
        <<~END
        #.###
        .##.#
        ##.##
        .#.#.
        .##.#
        END
      }
      it { is_expected.to eq 5 }
    end

    context "example 8" do
      let(:input) {
        <<~END
        #######
        #######
        #######
        #######
        #######
        #######
        #######
        END
      }
      it { is_expected.to eq 196 }
    end

    context "input" do
      let(:input) {
        File.read("day3/input").strip }
      it { is_expected.to eq 1110 }
    end
  end
end
