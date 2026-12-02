require "rspec"
require "active_support"
require "active_support/core_ext"

class Robot
  PATTERN = "roygbv"

  def initialize(program)
    @program = program
    @waypoint_indexes = PATTERN.split("").map.with_index { |v, i| [v, i] }.to_h
    @travelled_distance = 0
    @current_index = 0
  end

  attr_reader :program, :waypoint_indexes, :travelled_distance, :current_index

  def move(dist)
    @travelled_distance += dist
    @current_index = (@current_index + dist) % PATTERN.length
  end

  def dist_to(color)
    new_index = waypoint_indexes.fetch(color)
    dist = new_index - current_index
    dist += PATTERN.length if dist < 1 
    dist
  end

  def move_to(color)
    move(dist_to(color))
  end

  def trace
    program.split("").each do |instruction_color|
      move_to(instruction_color)
    end

    travelled_distance
  end

  def rearrange
    remaining_instructions = program.split("").group_by(&:itself).map { |v, a| [v, a.size] }.to_h

    new_program = ""

    until remaining_instructions.values.all?(&:zero?)
      available_colors = remaining_instructions.reject { |_, v| v.zero? }.map { |k, _| k }
      selected_color = available_colors.max_by { |c| dist_to(c) }

      new_program += selected_color
      move_to(selected_color)

      remaining_instructions[selected_color] -= 1
    end
    
    travelled_distance
  end
end


describe "Day 2" do
  describe "trace" do
    subject(:output) { Robot.new(program).trace }

    context "example 1" do
      let(:program) { "roygbv" }
      it { is_expected.to eq 11 }
    end

    context "example 2" do
      let(:program) { "vbgyor" }
      it { is_expected.to eq 30 }
    end

    context "example 3" do
      let(:program) { "vvvvvv" }
      it { is_expected.to eq 35 }
    end

    context "input" do
      let(:program) { File.read("day2/input").strip }
      it { is_expected.to eq 3577 }
    end
  end

  describe "rearrange" do
    subject(:output) { Robot.new(program).rearrange }

    context "example 1" do
      let(:program) { "vrvbvg" }
      it { is_expected.to eq 33 }
    end

    context "example 2" do
      let(:program) { "groovyyoyo" }
      it { is_expected.to eq 55 }
    end

    context "example 3" do
      let(:program) { "roygbvroygbvroygbv" }
      it { is_expected.to eq 103 }
    end

    context "input" do
      let(:program) { File.read("day2/input").strip }
      it { is_expected.to eq 5947 }
    end
  end
end
