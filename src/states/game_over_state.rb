# frozen_string_literal: true

require_relative '../game_data/game_data'

# class GameOverState handles what happens after the gameplay both in case of win or lose situation
class GameOverState < State
  def initialize(window, win:)
    super(window)
    @win = win

    @win_background = Gosu::Image.new('images/win.png')
    @lose_background = Gosu::Image.new('images/lose.png')
  end

  def draw
    if @win
      @win_background.draw(0, 0, 1)
      text = 'YOU WIN! CONGRATULATIONS!'
      Gosu::Font.new(48).draw_text(text, 75, 250, 1, 1, 1, Gosu::Color::WHITE)
      Gosu::Font.new(24).draw_text('Press R to restart...', 290, 320, 1, 1, 1, Gosu::Color::WHITE)
    else
      @lose_background.draw(0, 0, 1)
      text = 'YOU DIED! GAME OVER!'
      Gosu::Font.new(48).draw_text(text, 150, 250, 1, 1, 1, Gosu::Color::WHITE)
      Gosu::Font.new(24).draw_text('Press R to restart...', 280, 320, 1, 1, 1, Gosu::Color::WHITE)
    end
  end

  def button_down(id)
    return unless id == Gosu::KB_R

    data = GameData.new
    @window.change_state(StartState.new(@window, data))
  end
end
