# File.stat and File.lstat: what the file system says of a file. Loaded with a
# program that asks for either (RuBEAM.Loader).
class File
  def self.stat(path) = Stat.new(path)
  def self.lstat(path) = Stat.new(path, true)

  class Stat
    include Comparable
    attr_reader :size, :mode, :uid, :gid, :ino, :nlink

    def initialize(path, link = false)
      @size, @type, @mode, @mtime, @atime, @ctime, @uid, @gid, @ino, @nlink = __native__(:Files, :stat, path, link)
    end

    def mtime = Time.at(@mtime)
    def atime = Time.at(@atime)
    def ctime = Time.at(@ctime)
    def file? = @type == "regular"
    def directory? = @type == "directory"
    def symlink? = @type == "symlink"
    def zero? = @size == 0
    def size? = zero? ? nil : @size
    def ftype = file? ? "file" : symlink? ? "link" : @type == "device" ? "characterSpecial" : @type
    def world_readable? = @mode & 0o004 == 0 ? nil : @mode & 0o777
    def world_writable? = @mode & 0o002 == 0 ? nil : @mode & 0o777
    def <=>(other) = other.is_a?(Stat) ? mtime <=> other.mtime : nil
  end
end
