class Basket
  def initialize(catalogue: [], delivery_rules: [], offers_config: [])
    @catalogue = catalogue.map do |p|
      p.merge('price' => to_cents(p['price']))
    end
    @delivery_rules = delivery_rules.map do |r|
      r.merge(
        'threshold' => to_cents(r['threshold']),
        'charge' => to_cents(r['charge'])
      )
    end
    @offers_config = offers_config.map do |o|
      o = o.dup
      o['condition']['threshold'] = to_cents(o['condition']['threshold']) if o.dig('condition', 'threshold')
      o['benefit']['value'] = to_cents(o['benefit']['value']) if o.dig('benefit', 'type') == 'fixed_discount'
      o
    end
    @items = []
  end

  def add(code)
    raise "Unknown code #{code}" unless product_for(code)

    @items << code
  end

  def total
    subtotal = @items.sum { |c| product_for(c)['price'] }
    subtotal -= apply_offers
    subtotal += delivery_charge(subtotal)
    format('%.2f', subtotal / 100.0)
  end

  private

  def product_for(code)
    @catalogue.find { |p| p['code'] == code }
  end

  def total_for_products(items)
    items.sum { |code| product_for(code)['price'] }
  end

  def apply_offers
    @offers_config.sum { |offer| apply_offer(offer) }
  end

  def apply_offer(offer)
    applicable_items = @items.select { |code| offer['applies_to'].include?(code) }

    return 0.0 unless meets_condition?(offer['condition'], applicable_items)

    calculate_benefit(offer['benefit'], applicable_items)
  end

  def meets_condition?(condition, items)
    case condition['type']
    when 'pairs'
      items.count >= condition['min_quantity']
    when 'min_quantity'
      items.count >= condition['min_quantity']
    when 'total_over'
      total_for_products(items) > condition['threshold']
    else
      false
    end
  end

  def calculate_benefit(benefit, items)
    case benefit['type']
    when 'percentage_discount'
      percentage = benefit['value'] / 100.0
      if benefit_applies_per_pair?(benefit)
        pairs = items.count / 2
        price_cents = product_for(items.first)['price']
        (pairs * (price_cents * percentage)).round
      else
        items.sum { |code| (product_for(code)['price'] * percentage).round }
      end
    when 'fixed_discount'
      items.count * benefit['value']
    else
      0.0
    end
  end

  def benefit_applies_per_pair?(benefit)
    @offers_config.any? { |o| o['benefit'] == benefit && o['condition']['type'] == 'pairs' }
  end

  def delivery_charge(subtotal_cents)
    rule = @delivery_rules.sort_by { |r| r['threshold'] }
                          .find { |r| subtotal_cents < r['threshold'] }
    rule ? rule['charge'] : 0.0
  end

  def to_cents(value)
    (value * 100).round
  end
end
