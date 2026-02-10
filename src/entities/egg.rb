# frozen_string_literal: true

# class Egg holds everything about the egg entity
class Egg
  attr_reader :x, :y, :hp, :max_hp

  def initialize(x:, y:, health:)
    @x = x
    @y = y
    @max_hp = 100
    @hp = health
    @radius = 20

    @shield = false

    @image_normal = Gosu::Image.new('images/egg.png')
    @image_shield = Gosu::Image.new('images/egg_shield.png')
  end

  def damage(amount)
    return if @shield

    @hp -= amount
    @hp = 0 if @hp.negative?
  end

  def dead?
    @hp <= 0
  end

  def draw
    if @shield
      @image_shield.draw(@x - @image_shield.width / 2, @y - @image_shield.height / 2, 5)
    else
      @image_normal.draw(@x - @image_normal.width / 2, @y - @image_normal.height / 2, 5)
    end
  end

  def activate_shield
    @shield = true
  end

  def deactivate_shield
    @shield = false
  end
end
