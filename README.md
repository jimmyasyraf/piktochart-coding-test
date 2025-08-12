# Piktochart Coding Test

## Overview
This is a Ruby implementation of the shopping basket described in the Piktochart coding test.

It supports:
- **Product catalogue** defined in JSON (`catalogue.json`) as an array of products with prices in **dollars**.
- **Delivery rules** defined in JSON with thresholds/charges in **dollars**.
- **Special offers** defined in JSON (`offers.json`) with conditions and benefits, fully configurable.
- **Prices stored internally in cents** to avoid floating point rounding errors.

The `Basket` class:
- Loads configuration from JSON files.
- Converts all monetary values to integer cents on initialization.
- Applies offers and delivery rules entirely from JSON data.
- Outputs final totals formatted in dollars.

## Example Usage

```ruby
require "json"
require_relative "basket"

catalogue = JSON.parse(File.read("data/catalogue.json"))
offers_config = JSON.parse(File.read("data/offers.json"))
delivery_rules = JSON.parse(File.read("data/delivery_rules.json"))

basket = Basket.new(
  catalogue: catalogue,
  delivery_rules: delivery_rules,
  offers_config: offers_config
)

basket.add("B01")
basket.add("G01")
puts basket.total # => "37.85"
```

## Running the Tests

1. Install dependencies
```
bundle install
```

2. Run the tests
```
ruby basket_test.rb
```
