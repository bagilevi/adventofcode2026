require_relative "../spec_helper"
require_relative "airfield_lights"

describe "Day 6" do
  context "example" do
    let(:manual) {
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
    subject(:instance) { AirfieldLights.new(manual) }

    describe "light in the middle" do
      subject(:middle_num) { instance.middle_num }
      it { is_expected.to eq 6 }
    end

    describe "orientation" do
      let(:known_coordinates) {
        {
          1 => [11, 20],
          2 => [10, 22],
          3 => [12, 20],
        }
      }

      fit "determines the coordinates for other lights" do
        expect(instance.pos_of(7).to_a).to eq([12, 22])
      end
    end
  end

  context "puzzle" do
    subject(:instance) { AirfieldLights.new(manual) }

    describe "light in the middle" do
      subject(:middle_num) { instance.middle_num }
      it { is_expected.to eq 1352 }
    end
  end
end
