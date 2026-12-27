# `require "pathname"` for RuBEAM: path arithmetic on strings, and the file
# system through File and Dir (Rails::Paths asks `exist?`, `glob`, `realpath`).
require "fileutils"

class Pathname
  attr_reader :path

  def initialize(path)
    path = path.to_path if path.respond_to?(:to_path)
    raise TypeError, "Pathname.new requires a String, #to_path or #to_str" unless path.respond_to?(:to_str)

    @path = path.to_str
  end

  def to_s = @path
  def to_path = @path
  def inspect = "#<Pathname:#{@path}>"
  def ==(other) = other.is_a?(Pathname) && other.path == @path
  def absolute? = @path.start_with?("/")
  def relative? = !absolute?
  def root? = @path == "/"
  def basename(ext = nil) = Pathname.new(ext ? __basename(@path).delete_suffix(ext) : __basename(@path))
  def dirname = Pathname.new(@path.include?("/") ? (@path.rindex("/").zero? ? "/" : @path[0, @path.rindex("/")]) : ".")
  def extname = (b = __basename(@path); i = b.rindex("."); i.nil? || i.zero? ? "" : b[i..])
  def join(*parts) = parts.reduce(self) { |a, b| a + b }

  # (each `..` the other starts with takes off a name of this one)
  def +(other)
    rest = other.to_s
    return Pathname.new(rest) if rest.start_with?("/")

    dir = @path.sub(/(?<=[^\/])\/+\z/, "")
    dir = "" if dir == "."
    while (m = rest.match(/\A\.\.?(\/+|\z)/))
      if m[0].start_with?("..")
        break if dir == "" || dir == ".." || dir.end_with?("/..")
        dir = dir.sub(/(\A|\/+)[^\/]+\z/) { $1 == "/" && $~.pre_match == "" ? "/" : "" }
        dir = "" if dir == "."
      end
      rest = m.post_match
    end
    return Pathname.new(dir == "" ? "." : dir) if rest == ""

    Pathname.new(dir == "" || dir.end_with?("/") ? dir + rest : "#{dir}/#{rest}")
  end

  def /(other) = self + other

  def each_filename
    @path.split("/").reject(&:empty?).each { |f| yield f }
    nil
  end

  # (from this one up, and back)
  def ascend
    return to_enum(:ascend) unless block_given?
    at = @path
    loop do
      yield Pathname.new(at)
      up = File.dirname(at)
      break if up == at || (up == "." && !at.start_with?("."))
      at = up
    end
    nil
  end

  def descend(&block)
    all = ascend.to_a.reverse
    block ? (all.each(&block); nil) : all.each
  end

  def sub(...) = Pathname.new(@path.sub(...))
  def fnmatch(pattern, *flags) = File.fnmatch(pattern, @path, *flags)
  def fnmatch?(pattern, *flags) = File.fnmatch?(pattern, @path, *flags)
  def ftype = File.stat(@path).ftype
  def lstat = File.lstat(@path)
  def size? = File.size?(@path)
  def open(...) = File.open(@path, ...)
  def rename(to) = File.rename(@path, to.to_s)
  def mkdir(*mode) = Dir.mkdir(@path, *mode)
  def rmdir = Dir.rmdir(@path)
  def unlink = directory? ? Dir.unlink(@path) : File.unlink(@path)
  def each_entry(&block) = entries.each(&block)

  def mkpath(mode: nil)
    FileUtils.mkdir_p(@path)
    self
  end

  def rmtree(noop: nil, verbose: nil, secure: nil)
    FileUtils.rm_rf(@path)
    self
  end

  def hash = @path.hash
  def eql?(other) = self == other
  def <=>(other) = other.is_a?(Pathname) ? @path <=> other.path : nil
  def parent = self + ".."
  def sub_ext(ext) = Pathname.new(@path.delete_suffix(extname) + ext)

  # "a/./b/../c" -> "a/c", without the file system
  def cleanpath
    abs = absolute?
    out = []
    @path.split("/").each do |part|
      next if part.empty? || part == "."
      if part == ".." && !out.empty? && out.last != ".."
        out.pop
      elsif part != ".." || !abs
        out << part
      end
    end
    s = out.join("/")
    Pathname.new(abs ? "/#{s}" : (s.empty? ? "." : s))
  end

  def relative_path_from(base)
    from = Pathname.new(base.to_s).cleanpath.to_s.split("/").reject(&:empty?)
    to = cleanpath.to_s.split("/").reject(&:empty?)
    from, to = from.drop(1), to.drop(1) while !from.empty? && !to.empty? && from.first == to.first
    parts = [".."] * from.size + to
    Pathname.new(parts.empty? ? "." : parts.join("/"))
  end

  def exist? = File.exist?(@path)
  def file? = File.file?(@path)
  def directory? = File.directory?(@path)
  def readable? = File.readable?(@path)
  def writable? = File.writable?(@path)
  def symlink? = File.symlink?(@path)
  def size = File.size(@path)
  def zero? = File.zero?(@path)
  def empty? = directory? ? Dir.children(@path).empty? : File.zero?(@path)
  def mtime = File.mtime(@path)
  def binread(*) = File.binread(@path)
  def write(...) = File.write(@path, ...)
  def binwrite(...) = File.binwrite(@path, ...)
  def chmod(mode) = File.chmod(mode, @path)
  def stat = File.stat(@path)
  def delete = unlink
  def split = [dirname, basename]
  def each_child(with_dir = true, &block) = children(with_dir).each(&block)
  def read(*) = File.read(@path)
  def readlines(*) = File.readlines(@path)
  def expand_path(dir = nil) = Pathname.new(dir ? File.expand_path(@path, dir.to_s) : File.expand_path(@path))
  def realpath(dir = nil) = Pathname.new(dir ? File.realpath(@path, dir.to_s) : File.realpath(@path))
  def children(with_dir = true) = Dir.children(@path).map { |c| with_dir ? self + c : Pathname.new(c) }
  def entries = Dir.entries(@path).map { |c| Pathname.new(c) }
  def glob(pattern) = Dir.glob(File.join(@path, pattern.to_s)).map { |f| Pathname.new(f) }
  def self.glob(pattern) = Dir.glob(pattern).map { |f| Pathname.new(f) }
  def self.pwd = Pathname.new(Dir.pwd)

  def __basename(p) = p == "/" ? "/" : p.delete_suffix("/").split("/").last.to_s
end

module Kernel
  def Pathname(p) = Pathname.new(p)
end
