# frozen_string_literal: true

# class State is a parent for all the other states
class State
  def initialize(window, data = nil)
    @window = window
    @data = data
  end

  def enter; end
  def exit; end
  def update; end
  def draw; end
  def button_down(id); end
end
