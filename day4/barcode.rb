class Barcode
  DEBUG = ENV["DEBUG"].in?(["1", "yes", "on"])
  ILLEGIBLE = "?"

  def initialize(str)
    @items = str.split("")
  end

  def length = @items.length
  def [](i) = @items[i]

  def self.sum_of_min_instructions(inputs)
    inputs.map(&method(:new)).map(&:min_instructions).sum
  end

  def min_instructions
    trace "---"
    trace(__method__ => { items: @items.join })

    # Try each length and return as soon as we find a match
    (1..length).each do |inst_len|
      instructions = @items[0..(inst_len - 1)]
      trace(inst_len:, instructions: instructions.join)

      # See if this instruction matches
      matched = match_instructions_repeatedly!(instructions)
      if matched
        trace(__method__ => { return: instructions.length, instructions: instructions.join, input: @items.join })
        return instructions.length
      end
    end

    # Even in the worst case scenario we should have returned from the iteration with a length of the barcode
    raise "Internal error: should have returned by now"
  end

  # Checks if the instruction matches for the barcode.
  # It updates the wildcards in the instructions if necessary.
  # Returns true if can be matched, false if not.
  def match_instructions_repeatedly!(instructions, start_index: 0)
    trace(__method__ => { instructions: instructions.join, start_index: } )
    i = start_index
    while i < length
      trace(__method__ => { while: {i:, length:} })
      result = match_instructions!(instructions, start_index: i)
      return false if !result

      i += instructions.length
    end
    trace(__method__ => { while_exit: {i:, length:} })

    true
  end

  def match_instructions!(instructions, start_index: 0)
    trace(__method__ => { items: @items.join, instructions: instructions.join, start_index:})
    instructions.each_with_index do |instr_item, i|
      # Ran out of barcode => any instruction matches
      if start_index + i >= @items.length
        trace(__method__ => { return: true, instructions: })
        return true
      end

      barcode_color = @items[start_index + i]
      trace(__method__ => { instr_item:, i:, barcode_color: })


      # Barcode item illegible => any instruction works
      next if barcode_color == ILLEGIBLE

      # Barcode item legible and the instruction contains a wildcard => replace wildcard with color
      if instr_item == ILLEGIBLE
        instructions[i] = barcode_color
        next
      end

      # Barcode item matches instruction
      next if instr_item == barcode_color

      # Barcode item incompatible with instruction
      trace(__method__ => { return: false })
      return false
    end

    trace(__method__ => { return: true, instructions: })
    true
  end

  def trace(*v) = (p(*v) if DEBUG)
end

