# frozen_string_literal: true

# class Bullet handles movement of the bullet and if the bullet is off the screen
class Bullet
  attr_reader :x, :y, :radius, :damage

  def initialize(x:, y:, target_x:, target_y:, damage:)
    @x = x
    @y = y
    @radius = 4
    @speed = 8
    @damage = damage

    dx = target_x - x
    dy = target_y - y
    distance = Math.sqrt(dx * dx + dy * dy)

    @vx = dx / distance * @speed
    @vy = dy / distance * @speed
  end

  def update
    @x += @vx
    @y += @vy
  end

  def draw
    Gosu.draw_rect(@x - 2, @y - 2, 4, 4, Gosu::Color::YELLOW, 5)
  end

  def off_screen?(width, height)
    @x.negative? || @x > width || @y.negative? || @y > height
  end
end
