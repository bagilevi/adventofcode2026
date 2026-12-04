require_relative "../spec_helper"
require_relative "barcode"

describe "Day 4" do
  describe "Barcode printing instructions" do
    describe "#min_instructions" do
      let(:instance) { Barcode.new(input) }
      subject(:min_instructions) { instance.min_instructions }

      context "when it's a repeating pattern or 'rgb'" do
        let(:input) { "rgbrgbrgbr" }
        it { is_expected.to eq 3 }
      end

      context "when it contains an illegible color at the start" do
        let(:input) { "?rv" }
        it { is_expected.to eq 2 } # 'vr'
      end

      context "when many illegible" do
        let(:input) { "o??v???y" }
        it { is_expected.to eq 5 } # 'ovyvo'
      end

      context "when many illegible 2" do
        let(:input) { "??bg?v??" }
        it { is_expected.to eq 4 } # 'bvbg'
      end

      context "when all except one is illegible" do
        let(:input) { "??b?????" }
        it { is_expected.to eq 1 } # 'b'
      end

      context "when it's all illegible" do
        let(:input) { "???" }
        it { is_expected.to eq 1 } # any instruction works
      end

      context "?v??vgb" do
        let(:input) { "?v??vgb" }
        it { is_expected.to eq 3 } # vgb
      end

      context "puzzle 2 example" do
        let(:input) { "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r" }
        it { is_expected.to eq 16 } # rrovbrgogryybvro 
      end

      context "puzzle 2" do
        let(:input) { File.read("day4/input").strip.split("\n").join }
        it { is_expected.to eq 1782 }
      end
    end

    describe ".sum_of_min_instructions" do
      subject { Barcode.sum_of_min_instructions(inputs)}

      context "example 1" do
        let(:inputs) {
          <<~INPUT.strip.split("\n")
            rgbrgbrgbr
            ?rv
            o??v???y
            ??bg?v??
            ??b?????
            ???
          INPUT
        }
        it { is_expected.to eq 16 }
      end

      context "puzzle" do
        let(:inputs) { File.read("day4/input").strip.split("\n") }
        it { is_expected.to eq 8135 }
      end
    end
  end
end
