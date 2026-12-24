# frozen_string_literal: true

describe Enumerators::FlattenMerge do
  it "merges single-element enumerators in order" do
    result = Enumerators::FlattenMerge.new([[0], [1]]) { |a, b| a < b }.to_a

    expect(result).to eq([0, 1])
  end

  it "returns the elements of a lone enumerator" do
    result = Enumerators::FlattenMerge.new([[0, 1]]) { |a, b| a < b }.to_a

    expect(result).to eq([0, 1])
  end

  it "interleaves enumerators of different lengths, including an empty one" do
    result = Enumerators::FlattenMerge.new([[6], [0, 2, 4], [1, 3, 5], []]) { |a, b| a < b }.to_a

    expect(result).to eq([0, 1, 2, 3, 4, 5, 6])
  end
end
