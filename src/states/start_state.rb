# frozen_string_literal: true

# class StartState handles what is happening before the start of a gameplay
class StartState < State
  def draw
    @background = Gosu::Image.new('images/start.png')
    @background.draw(0, 0, 1)
    Gosu::Font.new(36).draw_text(
      'PROTECT THE EGG!',
      240, 260, 2, 1, 1, Gosu::Color::BLACK
    )

    Gosu::Font.new(25).draw_text(
      'Press ENTER to start...',
      290, 470, 2, 1, 1, Gosu::Color::BLACK
    )
  end

  def button_down(id)
    return unless id == Gosu::KB_RETURN

    @window.change_state(PlayState.new(@window, @data))
  end
end
