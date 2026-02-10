# frozen_string_literal: true

require_relative '../entities/player'
require_relative '../entities/egg'
require_relative '../entities/enemy'
require_relative '../entities/bullet'
require_relative '../entities/boss_enemy'

# class PlayState handles the gameplay
class PlayState < State
  def initialize(window, game_data)
    super(window)
    @data = game_data

    @background = Gosu::Image.new('images/map.png')
  end

  def enter
    @player = Player.new(x: 450, y: 300, health: @data.player_health)
    @egg = Egg.new(x: 400, y: 300, health: @data.egg_health)

    @font = Gosu::Font.new(20)

    @enemies = []

    @bullets = []

    @wave = @data.wave
    spawn_wave
  end

  def update
    @player.update(@window)

    # check if the egg is dead
    @window.change_state(GameOverState.new(@window, win: false)) if @egg.dead?

    # check if the player is dead
    if @player.hp <= 0
      @window.change_state(GameOverState.new(@window, win: false))
      return
    end

    # updating bullets and deleting the ones that are off border
    @bullets.each(&:update)

    @bullets.reject! do |bullet|
      bullet.off_screen?(@window.width, @window.height)
    end

    # handling the collisions between bullets and enemies
    @bullets.reject! do |bullet|
      hit = false

      @enemies.each do |enemy|
        dx = bullet.x - enemy.x
        dy = bullet.y - enemy.y
        distance = Math.sqrt(dx * dx + dy * dy)

        next unless distance < (bullet.radius + enemy.radius)

        enemy.apply_knockback(bullet)
        enemy.take_damage(bullet.damage)
        hit = true
        break
      end

      hit
    end

    # freeze logic
    if @data.freeze_bomb.positive? && Gosu.milliseconds > @data.freeze_timer && Gosu.button_down?(Gosu::KB_1)
      puts 'freeze activated'
      @data.freeze_timer = Gosu.milliseconds + 2000
      @data.freeze_bomb -= 1

      freeze_enemies
    end

    unfreeze_enemies if Gosu.milliseconds > @data.freeze_timer

    # player shield logic
    if @data.player_shield.positive? && Gosu.milliseconds > @data.player_shield_timer && Gosu.button_down?(Gosu::KB_3)
      puts 'player shield activated'
      @data.player_shield_timer = Gosu.milliseconds + 2000
      @data.player_shield -= 1

      @player.activate_shield
    end

    @player.deactivate_shield if Gosu.milliseconds > @data.player_shield_timer

    # egg shield logic
    if @data.egg_shield.positive? && Gosu.milliseconds > @data.egg_shield_timer && Gosu.button_down?(Gosu::KB_4)
      puts 'egg shield activated'
      @data.egg_shield_timer = Gosu.milliseconds + 2000
      @data.egg_shield -= 1

      @egg.activate_shield
    end

    @egg.deactivate_shield if Gosu.milliseconds > @data.egg_shield_timer

    # updating the money when enemies are killed and removing the dead enemies
    dead_count = @enemies.count(&:dead?)
    @data.money += dead_count * 5
    @enemies.reject!(&:dead?)

    # checking if the wave ended, when the wave number 10 ended -> win, else if every other wave ended -> shop state
    if @enemies.empty?
      @data.wave += 1
      @data.player_health = @player.hp
      @data.egg_health = @egg.hp
      if @data.wave > 10
        @window.change_state(GameOverState.new(@window, win: true))
      else
        @window.change_state(ShopState.new(@window, @data))
      end
    end

    # updating the enemies
    @enemies.each(&:update)

    # checking collisions with the player or the egg
    @enemies.each do |enemy|
      enemy.damage_target if enemy.touching_target?

      @player.take_damage(enemy.damage, enemy.x, enemy.y) if enemy.collides_with?(@player)

      # handling spawning enemies around the boss
      next unless enemy.is_a?(BossEnemy)
      next unless enemy.should_spawn_minions?

      spawn_minions_around(enemy)
    end
  end

  def draw
    @background.draw(0, 0, 1)
    @egg.draw

    @enemies.each(&:draw)

    @player.draw

    @font.draw_text("Egg HP: #{@egg.hp}", 10, 10, 2)
    @font.draw_text("Wave: #{@wave}", 10, 30, 2)
    @font.draw_text("Enemies: #{@enemies.size}", 10, 50, 2)
    @font.draw_text("Money: #{@data.money}", 10, 70, 2)
    @font.draw_text("Damage: #{10 + @data.damage_bonus}", 10, 90, 2)

    @font.draw_text(
      "HP: #{@player.hp}",
      700, 10, 1
    )

    boss = @enemies.find { |e| e.is_a?(BossEnemy) }
    draw_boss_hp(boss) if boss

    @bullets.each(&:draw)
  end

  def button_down(id)
    use_area_bomb if id == Gosu::KB_2

    return unless id == Gosu::MS_LEFT

    @bullets << @player.shoot(@window.mouse_x, @window.mouse_y, @data.damage_bonus)
  end

  #-------- freeze helper functions --------
  def freeze_enemies
    @enemies.each(&:freeze)
  end

  def unfreeze_enemies
    @enemies.each(&:unfreeze)
  end
  #-----------------------------------------

  #------- spawning helper functions -------
  def spawn_wave
    spawn_boss if @wave == 10
    enemy_count = 2 * @wave - 1
    enemy_count.times do
      spawn_enemy
    end
  end

  def spawn_boss
    boss = BossEnemy.new(
      x: @window.width / 2,
      y: 0,
      target: @egg
    )

    @enemies << boss
  end

  def spawn_enemy
    side = rand(4)
    type = rand(2)

    target = if type.zero?
               @egg
             else
               @player
             end

    x, y =
      case side
      when 0 then [0, rand(600)]
      when 1 then [800, rand(600)]
      when 2 then [rand(800), 0]
      else        [rand(800), 600]
      end

    @enemies << Enemy.new(x: x, y: y, target: target)
  end

  def spawn_minions_around(boss)
    # spawn four enemies that go for the player
    4.times do
      offset_x = rand(-50..50)
      offset_y = rand(-50..50)

      @enemies << Enemy.new(
        x: boss.x + offset_x,
        y: boss.y + offset_y,
        target: @player
      )
    end

    # spawn four enemies that go for the egg
    4.times do
      offset_x = rand(-50..50)
      offset_y = rand(-50..50)

      @enemies << Enemy.new(
        x: boss.x + offset_x,
        y: boss.y + offset_y,
        target: @egg
      )
    end
  end
  #-----------------------------------------

  #------ area bomb helper functions -------
  def use_area_bomb
    return unless @data.area_bomb.positive?

    activate_area_bomb
    @data.area_bomb -= 1
  end

  def activate_area_bomb
    radius = 250
    damage = 25

    @enemies.each do |enemy|
      dx = @player.x - enemy.x
      dy = @player.y - enemy.y
      distance = Math.sqrt(dx * dx + dy * dy)

      next unless distance < radius

      enemy.take_damage(damage)

      knockback_strength = damage * 0.5
      enemy.apply_bomb_knockback(dx, dy, distance, knockback_strength)
    end
  end
  #-----------------------------------------

  #-------- draw boss helper function ------
  def draw_boss_hp(boss)
    bar_width = 700
    bar_height = 10
    x = (@window.width - bar_width) / 2
    y = 580

    ratio = boss.hp.to_f / boss.max_hp
    filled = bar_width * ratio

    Gosu.draw_rect(x, y, bar_width, bar_height, Gosu::Color::GRAY, 10)
    Gosu.draw_rect(x, y, filled, bar_height, Gosu::Color::RED, 11)
  end
  #-----------------------------------------
end
