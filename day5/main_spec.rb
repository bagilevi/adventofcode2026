require_relative "../spec_helper"
require_relative "fancy_microwave"

describe "Day 5: Fancy Microwave" do
  subject(:microwave) { FancyMicrowave.new }

  describe "general microwave mechanics" do

    describe "[A]" do
      it "appends A to the displayed value" do
        expect(microwave.number).to eq 0
        microwave.press_button("[1]")
        expect(microwave.number).to eq 1
        microwave.press_button("[9]")
        expect(microwave.number).to eq 19
      end
    end

    describe "[*A]" do
      it "multiplies the displayed by A" do
        expect(microwave.number).to eq 0
        microwave.press_button("[*2]")
        expect(microwave.number).to eq 0

        microwave.press_button('[2]')
        microwave.press_button("[*9]")
        expect(microwave.number).to eq 18
      end
    end
    
    describe "[A->B]" do
      it "replaces all instances of A in the displayed value with B" do
        expect(microwave.number).to eq 0
        microwave.press_button("[0->8]")
        expect(microwave.number).to eq 8
        microwave.press_button("[8]")
        microwave.press_button("[1]")
        microwave.press_button("[8]")
        expect(microwave.number).to eq 8818
      end
    end

    describe "[oct]" do
      it "replaces the value with its octal representation" do
        microwave.press_button_sequence("[1] [2] [3] [oct]")
        expect(microwave.number).to eq 173
        microwave.press_button("[oct]")
        expect(microwave.number).to eq 255
      end
    end

    describe "[bksp]" do
      it "removes the rightmost digit" do
        microwave.press_button_sequence("[1] [2] [3] [bksp]")
        expect(microwave.number).to eq 12
        microwave.press_button("[bksp]")
        expect(microwave.number).to eq 1
        microwave.press_button("[bksp]")
        expect(microwave.number).to eq 0
        microwave.press_button("[bksp]")
        expect(microwave.number).to eq 0
      end
    end
  end

  describe "list of reachable numbers" do
    subject { FancyMicrowave.new(buttons).reachable_numbers_sum(max_presses: 3) }

    context "example" do
      let(:buttons) { '[9] [*9] [/2] [1->9] [oct] [bksp]' }
      it { is_expected.to eq 4268 }
    end

    context "puzzle" do
      let(:buttons) { '[5] [*7] [*6] [1->9] [oct] [bksp] [9] [/2] [0->8]' }
      it { is_expected.to eq 26904 }
    end
  end

  describe "list of reachable numbers with max displayed digits" do
    subject { FancyMicrowave.new(buttons).reachable_numbers_sum(max_digits: 4) }

    context "example" do
      let(:buttons) { '[9] [*9] [/2] [1->9] [oct] [bksp]' }
      it { is_expected.to eq 35332647 }
    end

    context "puzzle" do
      let(:buttons) { '[5] [*7] [*6] [1->9] [oct] [bksp] [9] [/2] [0->8]' }
      it { is_expected.to eq 43594368 }
    end
  end

end
