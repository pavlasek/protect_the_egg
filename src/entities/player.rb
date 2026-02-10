# frozen_string_literal: true

require_relative 'bullet'

# class Player handles player movement, draw and update
class Player
  attr_reader :x, :y, :radius, :hp, :max_hp

  def initialize(x:, y:, health:)
    @x = x
    @y = y
    @speed = 4
    @size = 30

    @radius = 15
    @max_hp = 100
    @hp = health

    @velocity_x = 0.0
    @velocity_y = 0.0

    @invulnerable_until = 0

    @shield = false

    @image_normal = Gosu::Image.new('images/player.png')
    @image_shield = Gosu::Image.new('images/player_shield.png')
  end

  def update(window)
    move_x = 0
    move_y = 0

    move_x -= 1 if window.button_down?(Gosu::KB_A)
    move_x += 1 if window.button_down?(Gosu::KB_D)
    move_y -= 1 if window.button_down?(Gosu::KB_W)
    move_y += 1 if window.button_down?(Gosu::KB_S)

    length = Math.sqrt(move_x * move_x + move_y * move_y)
    if length.positive?
      move_x /= length
      move_y /= length
    end

    @x += move_x * @speed
    @y += move_y * @speed

    @x += @velocity_x
    @y += @velocity_y

    @velocity_x = 0 if @velocity_x < 0.1
    @velocity_y = 0 if @velocity_y < 0.1

    @velocity_x *= 0.9
    @velocity_y *= 0.9
  end

  def draw
    if @shield
      @image_shield.draw(@x - @image_shield.width / 2, @y - @image_shield.height / 2, 5)
    else
      @image_normal.draw(@x - @image_normal.width / 2, @y - @image_normal.height / 2, 5)
    end
  end

  def shoot(mouse_x, mouse_y, damage_bonus)
    Bullet.new(
      x: @x,
      y: @y,
      target_x: mouse_x,
      target_y: mouse_y,
      damage: 10 + damage_bonus
    )
  end

  def take_damage(amount, source_x = nil, source_y = nil)
    return if @shield
    return if invulnerable?

    @hp -= amount
    @hp = 0 if @hp.negative?
    @invulnerable_until = Gosu.milliseconds + 500

    return unless source_x && source_y

    apply_knockback(source_x, source_y)
  end

  def apply_knockback(source_x, source_y)
    dx = @x - source_x
    dy = @y - source_y
    distance = Math.sqrt(dx * dx + dy * dy)
    return if distance.zero?

    strength = 10.0
    @velocity_x = (dx / distance) * strength
    @velocity_y = (dy / distance) * strength
  end

  def invulnerable?
    Gosu.milliseconds < @invulnerable_until
  end

  def damage(amount)
    @hp -= amount
    @hp = 0 if @hp.negative?
  end

  def activate_shield
    @shield = true
  end

  def deactivate_shield
    @shield = false
  end
end
