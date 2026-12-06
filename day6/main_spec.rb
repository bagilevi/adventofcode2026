require_relative "../spec_helper"
require_relative "airfield_lights"

describe "Day 6" do
  context "light in the middle" do
    subject { AirfieldLights.new(input).middle_num }

    context "example" do
      let(:input) {
        <<~INPUT
          7-8
          6-9,8
          1-4,6
          5-7,6,2
          9-2,4
          3-1
          8-3
        INPUT
      }
      it { is_expected.to eq 6 }
    end

    context "puzzle" do
      let(:input) { File.read("day6/input") }

      it { is_expected.to eq 1352 }
    end
  end
end
