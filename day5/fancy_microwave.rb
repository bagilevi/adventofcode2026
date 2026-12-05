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
    build_buttons(buttons).each(&method(:press_button))
  end

  def reachable_numbers_sum(max_digits: nil, max_presses: nil)
    sheet = InstructionSheet.new
    collect_reachable_numbers(microwave: self, sheet:, max_digits:, max_presses:)

    trace(final_sheet: sheet)
    sheet.numbers.sum
  end

  def collect_reachable_numbers(microwave:, sheet:, max_digits:, max_presses:, button_sequence: [])
    trace(collect_reachable_numbers_with_max_digits: { starting_number: microwave.number, max_digits: })

    # Breadth-first search

    checked_numbers = Set.new
    numbers_to_check = Set.new

    # Insert the 0
    if sheet.blank?
      sheet.add(microwave.number, [], microwave:)
      numbers_to_check << microwave.number
      newly_added_numbers = Set.new([microwave.number])
    end

    # Until there are numbers to check, pick one and try all buttons on it
    # and insert any new numbers into the sheet.
    while numbers_to_check.any?
      number = numbers_to_check.first

      microwave = sheet.microwave_for(number)
      button_sequence = sheet.buttons_for(number)

      trace(checked_numbers:, numbers_to_check:)
      trace(continuing_from: { number:, button_sequence: })

      if max_presses.blank? || button_sequence.length < max_presses
        buttons.each do |button|
          trace(trying: { button: })

          new_microwave = microwave.clone
          new_microwave.press_button(button)
          new_number = new_microwave.number

          if max_digits.present? && new_number.to_s.length > max_digits
            trace(max_digits_exceeded: { new_number: })
            next
          end

          new_button_sequence = [*button_sequence, button]
          trace(new_button_sequence:)

          unless sheet.has_number?(new_number)
            # Add to the sheet (attach microwave instance so we can continue searching efficiently)
            sheet.add(new_number, new_button_sequence, microwave: new_microwave)
            numbers_to_check << new_number unless checked_numbers.member?(new_number)
          end
          trace(starting_number: microwave.number, new_number:, sheet:, button_sequence: new_button_sequence)
        end
      end
    
      numbers_to_check.delete(number)
      checked_numbers << number
    end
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

  def add(number, button_sequence, microwave:)
    @map[number] = { button_sequence:, microwave: }
  end

  def buttons_for(number)
    @map[number]&.[](:button_sequence)
  end

  def microwave_for(number)
    @map[number]&.[](:microwave)
  end

  def blank? = @map.blank?
  def any? = !blank?

  def has_number?(number) = @map.key?(number)

  def numbers = @map.keys

  def inspect
    "#<#{
      @map.map { |number, value|
        "#{number}: #{value[:button_sequence].map(&:code).join}"
    }.join("; ")
    }>"
  end
end
