require_relative "../spec_helper"
require_relative "../init"
require_relative "password_search"

describe Day8::PasswordSearch do
  subject(:instance) { described_class.new(seed:, password_start:, password_length:) }

  context "example" do
    let(:seed) { "abcde" }
    let(:password_start) { 60 }
    let(:password_length) { 8 }

    describe "password" do
      subject(:password) { instance.password }
      it { is_expected.to eq "dceacbed" }
    end
  end

  context "puzzle" do
    let(:seed) { "grbnkwpq" }
    let(:password_start) { 1349 }
    let(:password_length) { 16 }

    describe "password" do
      subject(:password) { instance.password }
      it { is_expected.to eq "dceacbed" }
    end
  end
end
