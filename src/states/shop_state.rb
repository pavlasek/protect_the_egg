# frozen_string_literal: true

require_relative '../game_data/shop_items'

# class ShopState handles shopping between the waves
class ShopState < State
  def initialize(window, game_data)
    super(window)
    @data = game_data
    @font = Gosu::Font.new(24)
  end

  def draw
    Gosu.draw_rect(0, 0, 800, 600, Gosu::Color::BLACK)
    @font.draw_text('SHOP', 300, 50, 1)
    SHOP_ITEMS.each_with_index do |item, i|
      y_offset = 100 + (i * 40)
      @font.draw_text("#{i + 1}) #{item[:name]} - #{item[:cost]} coins", 100, y_offset, 1)

      @font.draw_text("Money: #{@data.money}", 100, 10, 1)
    end

    @font.draw_text('Press the NUMBER to purchase the item...', 100, 400, 1)
    @font.draw_text('Press ENTER to continue...', 450, 500, 1)
  end

  def button_down(id)
    if id == Gosu::KB_RETURN
      @window.change_state(PlayState.new(@window, @data))
    else # shoping with numbers 1 - 7
      return unless [Gosu::KB_1, Gosu::KB_2, Gosu::KB_3, Gosu::KB_4, Gosu::KB_5, Gosu::KB_6, Gosu::KB_7].include?(id)

      index = id - Gosu::KB_1
      item = SHOP_ITEMS[index]

      # check if there is enough money to buy stuff
      if @data.money >= item[:cost]
        item[:apply].call(@data)
        @data.money -= item[:cost]
      else
        puts 'Not enough money!'
      end
    end
  end
end
