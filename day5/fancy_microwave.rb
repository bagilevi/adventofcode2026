require_relative "../lib/debug_tracing"

class FancyMicrowave
  include DebugTracing

  (Button = Struct.new(:code, :apply_proc)).class_eval do
    def apply(current) = apply_proc.(current)
    def inspect = code
  end

  BUTTON_TYPES = {
    %r{(\d)} => ->(match) {
      a = match[1].to_i
      ->(current) { current * 10 + a }
    },
    %r{\*(\d)} => ->(match) {
      a = match[1].to_i
      ->(current) { current * a }
    },
    %r{/(\d)} => ->(match) {
      a = match[1].to_i
      ->(current) { current / a }
    },
    %r{(\d)->(\d)} => ->(match) {
      a = match[1]
      b = match[2]
      ->(current) { current.to_s.gsub(a, b).to_i }
    },
    %r{oct} => ->(_) {
      ->(current) { current.to_s(8).to_i }
    },
    %r{bksp} => ->(_) {
      ->(current) { current / 10 }
    },
  }

  def initialize(buttons = nil)
    @number = 0
    trace(initialized: { number:, buttons: })
    @buttons = build_buttons(buttons)
  end

  def initialize_copy(original)
    trace(:initialize_copy)
    @number = original.number
    @buttons = original.buttons
  end

  attr_reader :number, :buttons

  def press_button(button)
    trace(press_button: { button: })
    button = build_button(button)
    @number = button.apply(number)
    trace(number:)
    self
  end

  def press_button_sequence(buttons)
    build_buttons.each(&method(:press_button))
  end

  def reachable_numbers_sum(max_presses:)
    sheet = InstructionSheet.new
    collect_reachable_numbers(microwave: self, sheet:, max_presses:)

    trace(final_sheet: sheet)
    sheet.numbers.sum
  end

  def collect_reachable_numbers(microwave:, sheet:, max_presses:, button_stack: [])
    trace(collect_reachable_numbers: { starting_number: microwave.number, max_presses: })
    return if max_presses.zero?

    buttons.inject(Set.new) { |r, button|
      trace(button:)
      trace(a: microwave.number)
      m = microwave.clone
      m.press_button(button)
      new_number = m.number
      new_button_stack = [*button_stack, button]
      sheet.add(new_number, new_button_stack) unless sheet.has_number?(new_number)
      trace(starting_number: microwave.number, max_presses:, new_number:, sheet:, button_stack: new_button_stack)

      collect_reachable_numbers(microwave: m, sheet:, max_presses: max_presses - 1, button_stack: new_button_stack)
    }
  end

  private

  def build_button(s)
    return s if s.is_a?(Button)

    BUTTON_TYPES.each do |regex, builder_proc|
      full_regex = Regexp.new("^\\[#{regex.source}\\]$")
      if m = full_regex.match(s)
        apply_proc = builder_proc.(m)
        return Button.new(s, apply_proc)
      end
    end
    raise "Could not find a matching button type for #{s.inspect}"
  end

  def build_buttons(s)
    return if s.blank?
    s.strip.split(/\s+/).map(&method(:build_button))
  end
end

# The instruction sheet containing a mapping of numbers
# to button sequences.
class InstructionSheet
  def initialize
    @map = {} # Maps a number to a sequence of buttons
  end

  def add(number, button_sequence) = @map[number] = button_sequence

  def has_number?(number) = @map.key?(number)

  def numbers = @map.keys

  def pretty_print(pp)
    pp.group(1, "#<", ">") do
      pp.breakable
      @map.each do |number, button_sequence|
        pp.text "#{number}=#{@button_sequence}"
      end
    end
  end

  def inspect
    "#<#{
      @map.map { |number, button_sequence|
        "#{number}: #{button_sequence.map(&:code).join}"
    }.join("; ")
    }>"
  end
end
