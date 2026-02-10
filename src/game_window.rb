# frozen_string_literal: true

require_relative 'states/state'
require_relative 'states/start_state'
require_relative 'states/play_state'
require_relative 'states/game_over_state'
require_relative 'states/shop_state'
require_relative 'game_data/game_data'

class GameWindow < Gosu::Window
  def initialize
    super(800, 600)
    self.caption = 'Protect the Egg!'

    @game_data = GameData.new
    change_state(StartState.new(self, @game_data))
  end

  def change_state(state)
    @state&.exit
    @state = state
    @state.enter
  end

  def update
    @state.update
  end

  def draw
    @state.draw
  end

  def button_down(id)
    close if id == Gosu::KB_ESCAPE
    @state.button_down(id)
  end
end
