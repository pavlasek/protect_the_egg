# frozen_string_literal: true

require_relative 'enemy'

# class BossEnemy inherits from the basic Enemy and hold everything about the final boss
class BossEnemy < Enemy
  attr_reader :max_hp

  def initialize(x:, y:, target:)
    super

    @radius = 40
    @base_speed = 0.5
    @base_damage = 5

    @max_hp = 500
    @hp = max_hp

    @spawn_cooldown = 3000
    @next_spawn_time = Gosu.milliseconds + @spawn_cooldown

    @image_normal = Gosu::Image.new('images/boss_normal.png')
    @image_angry  = Gosu::Image.new('images/boss_angry.png')
  end

  def draw
    if angry?
      @image_angry.draw(@x - @image_angry.width / 2, @y - @image_normal.height / 2, 5)
    else
      @image_normal.draw(@x - @image_normal.width / 2, @y - @image_normal.height / 2, 5)
    end
  end

  # when on 50% of health the final boss becomes angry, that means that he moves faster, is stronger and spawns minions quicker
  def angry?
    @hp <= (@max_hp * 0.5)
  end

  def update
    if angry?
      @speed = @base_speed * 4
      @damage = @base_damage * 5
    else
      @speed = @base_speed
      @damage = @base_damage
    end

    super
  end

  def should_spawn_minions?
    return false if dead?

    if Gosu.milliseconds >= @next_spawn_time
      @next_spawn_time = Gosu.milliseconds + spawn_interval
      true
    else
      false
    end
  end

  def spawn_interval
    angry? ? 500 : 3000
  end
end
