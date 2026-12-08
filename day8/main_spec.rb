require_relative "../spec_helper"
require_relative "../init"
require_relative "password_search"

describe Day8::PasswordSearch do
  subject(:instance) { described_class.new(seed:, password_start:, password_length:) }

  describe "password" do
    subject(:password) { instance.password }

    context "example" do
      let(:seed) { "abcde" }
      let(:password_start) { 60 }
      let(:password_length) { 8 }

      it { is_expected.to eq "dceacbed" }

      context "when part of the seed" do
        let(:password_start) { 1 }
        let(:password_length) { 2 }

        it { is_expected.to eq "ab" }
      end

      context "when 1 iteration is needed" do
        let(:password_start) { 6 }
        let(:password_length) { 1 }

        it { is_expected.to eq "a" }
      end

      context "when 2 iterations are needed" do
        let(:password_start) { 7 }
        let(:password_length) { 2 }

        it { is_expected.to eq "cb" }
      end
    end

    # SLOW, remove the x to enable
    xcontext "example 2" do
      let(:seed) { "abcde" }
      let(:password_start) { 100_000_000_000_000 + 60 }
      let(:password_length) { 8 }

      describe "password" do
        subject(:password) { instance.password }
        it { is_expected.to eq "edebcaac" }
      end
    end

    context "puzzle" do
      let(:seed) { "grbnkwpq" }
      let(:password_start) { 1349 }
      let(:password_length) { 16 }

      describe "password" do
        subject(:password) { instance.password }
        it { is_expected.to eq "krbknbpwkngqpwkr" }
      end
    end

    # SLOW, remove the x to enable
    xcontext "puzzle 2" do
      let(:seed) { "grbnkwpq" }
      let(:password_start) { 100_000_000_000_000 + 1349 }
      let(:password_length) { 16 }

      describe "password" do
        subject(:password) { instance.password }
        it { is_expected.to eq "bgqkwkrbgqpwnkrb" }
      end
    end
  end
end
