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

    describe "orientation fixer" do
      let(:known_positions) {
        {
          1 => [11, 20],
          2 => [10, 22],
          3 => [12, 20],
        }
      }
      # {a: 1, k_pos: (11,20), pos: (2,1)}
      # {a: 2, k_pos: (10,22), pos: (0,2)}
      # {a: 3, k_pos: (12,20), pos: (2,0)}

      subject(:instance) { AirfieldLights.new(manual, known_positions:) }

      it "determines the coordinates for other lights" do
        expect(instance.pos_of(7).to_a).to eq([12, 22])
      end
    end
  end

  context "puzzle" do
    subject(:instance) { AirfieldLights.new(manual) }
    let(:manual) { File.read('day6/input') }

    describe "light in the middle" do
      subject(:middle_num) { instance.middle_num }
      it { is_expected.to eq 1352 }
    end

    describe "orientation fixer" do
      # {a: 1, k_pos: (47,30)           , pos: (36,13)}
      # {a: 2, k_pos: (29,59) (-18,+29) , pos: (7,31)} (-29,+18)
      # {a: 3, k_pos: (56,35) (+9,+5)   , pos: (31,4)} (-5,-9)
      # x = -y + 60 (swap: true, x_sign: -1, x_offset: 60 )
      # y = -x + 66 (swap: true, y_sign: -1, y_offset: 66 )

      let(:known_positions) {
        {
          1 => [47,30],
          2 => [29,59],
          3 => [56,35],
        }
      }

      subject(:instance) { AirfieldLights.new(manual, known_positions:) }

      it "determines the coordinates for other lights" do
        expect(instance.pos_of(1).to_a).to eq([47, 30])
        expect(instance.pos_of(2).to_a).to eq([29, 59])
        expect(instance.pos_of(3).to_a).to eq([56, 35])
        expect(instance.pos_of(2026).to_a).to eq([34, 55])
      end
    end
  end
end
