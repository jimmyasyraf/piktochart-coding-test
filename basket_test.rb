require "minitest/autorun"
require "json"
require_relative "basket"

class BasketTest < Minitest::Test
  def setup
    @catalogue = JSON.parse(File.read("data/catalogue.json"))
    @offers_config = JSON.parse(File.read("data/offers.json"))
    @delivery_rules = JSON.parse(File.read("data/delivery_rules.json"))
  end

  def test_example_baskets
    assert_equal "37.85", build_basket(["B01", "G01"]).total
    assert_equal "54.37", build_basket(["R01", "R01"]).total
    assert_equal "60.85", build_basket(["R01", "G01"]).total
    assert_equal "98.27", build_basket(["B01", "B01", "R01", "R01", "R01"]).total
  end

  private

  def build_basket(items)
    basket = Basket.new(
      catalogue: @catalogue,
      delivery_rules: @delivery_rules,
      offers_config: @offers_config
    )
    items.each { |code| basket.add(code) }
    basket
  end
end
