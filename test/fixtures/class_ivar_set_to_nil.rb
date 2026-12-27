# a class's instance variable set to nil is defined, as an object's is
class Formats
  singleton_class.attr_accessor :list
  @kept = nil

  class << self
    def list
      return @list if defined?(@list)
      :unset
    end

    # (looked for once, though there's none)
    def found
      return @found if defined?(@found)
      puts "looking"
      @found = nil
    end

    def kept? = defined?(@kept)
    def other? = defined?(@other)
  end
end

p Formats.list
Formats.list = 1
p Formats.list
Formats.list = nil
p Formats.list
p Formats.found, Formats.found
p Formats.kept?, Formats.other?
