# frozen_string_literal: true

# class GameData holds information about stuff that has to go through states
class GameData
  attr_accessor :money, :damage_bonus, :wave, :player_health, :egg_health, :player_shield, :egg_shield, :area_bomb,
                :freeze_bomb, :freeze_timer, :egg_shield_timer, :player_shield_timer

  def initialize
    @money = 70
    @damage_bonus = 0
    @wave = 1
    @player_health = 100
    @egg_health = 100

    @player_shield = 0
    @egg_shield = 0
    @area_bomb = 0
    @freeze_bomb = 0

    @freeze_timer = 0

    @egg_shield_timer = 0
    @player_shield_timer = 0
  end
end
