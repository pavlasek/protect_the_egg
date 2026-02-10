# frozen_string_literal: true

# class Enemy holds eveything about enemies - movement, damage control...
class Enemy
  attr_reader :x, :y, :radius, :hp, :damage

  def initialize(x:, y:, target:)
    @x = x
    @y = y
    @target = target
    @speed = 1.5
    @radius = 15
    @damage = 1
    @max_hp = 30
    @hp = @max_hp

    @velocity_x = 0
    @velocity_y = 0

    @frozen = false

    @enemy_egg = Gosu::Image.new('images/enemy_egg.png')
    @enemy_player = Gosu::Image.new('images/enemy_player.png')
  end

  def freeze
    @frozen = true
    @velocity_x = 0
    @velocity_y = 0
  end

  def unfreeze
    @frozen = false
  end

  def take_damage(amount)
    @hp -= amount
    @hp = 0 if @hp.negative?
  end

  def dead?
    @hp <= 0
  end

  def update
    return if @frozen

    dx = @target.x - @x
    dy = @target.y - @y
    distance = Math.sqrt(dx * dx + dy * dy)

    return if distance.zero?

    @x += dx / distance * @speed
    @y += dy / distance * @speed

    @x += @velocity_x
    @y += @velocity_y

    @velocity_x = 0 if @velocity_x < 0.1

    @velocity_y = 0 if @velocity_y < 0.1

    @velocity_x *= 0.9
    @velocity_y *= 0.9
  end

  def draw
    if @target.is_a?(Egg)
      @enemy_egg.draw(@x - @enemy_egg.width / 2, @y - @enemy_egg.height / 2, 5)
    else
      @enemy_player.draw(@x - @enemy_player.width / 2, @y - @enemy_player.height / 2, 5)
    end
  end

  def touching_target?
    dx = @target.x - @x
    dy = @target.y - @y
    Math.sqrt(dx * dx + dy * dy) < (@radius + 20)
  end

  def damage_target
    @target.damage(@damage)
  end

  def collides_with?(entity)
    dx = @x - entity.x
    dy = @y - entity.y
    distance = Math.sqrt(dx * dx + dy * dy)
    distance < (@radius + entity.radius)
  end

  def apply_knockback(bullet)
    dx = @x - bullet.x
    dy = @y - bullet.y
    distance = Math.sqrt(dx * dx + dy * dy)

    return if distance.zero?

    knockback_strength = 20 * 0.5
    @velocity_x += (dx / distance) * knockback_strength
    @velocity_y += (dy / distance) * knockback_strength
  end

  def apply_bomb_knockback(dx, dy, distance, knockback_strength)
    return if distance.zero?

    @velocity_x -= (dx / distance) * knockback_strength
    @velocity_y -= (dy / distance) * knockback_strength
  end
end
