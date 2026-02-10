# frozen_string_literal: true

# SHOP_ITEMS is what can be bought at the shop between waves
SHOP_ITEMS = [
  { name: '+Damage', cost: 50, apply: ->(data) { data.damage_bonus += 5 } },
  { name: '+Player HP', cost: 40, apply: ->(data) { data.player_health += 20 } },
  { name: '+Egg HP', cost: 30, apply: ->(data) { data.egg_health += 20 } },
  { name: 'Shield (Player)', cost: 60, apply: ->(data) { data.player_shield += 1 } },
  { name: 'Shield (Egg)', cost: 60, apply: ->(data) { data.egg_shield += 1 } },
  { name: 'Area Bomb', cost: 100, apply: ->(data) { data.area_bomb += 1 } },
  { name: 'Freeze', cost: 80, apply: ->(data) { data.freeze_bomb += 1 } }
].freeze
