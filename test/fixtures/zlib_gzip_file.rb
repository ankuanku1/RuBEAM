# Zlib::GzipWriter and GzipReader, and what Rack::Deflater does with them
require "zlib"
require "stringio"
require "tmpdir"

io = StringIO.new
gz = Zlib::GzipWriter.new(io)
gz.mtime = Time.at(1_000_000_000)
gz.orig_name = "notes.txt"
gz.comment = "about"
p gz.write("hello ", "world\n"), gz.pos
gz << "hello\n" << 12
gz.puts "a", ["b", "c"]
gz.print "x", 1
gz.printf("%03d\n", 7)
begin
  gz.mtime = 5
rescue Zlib::GzipFile::Error => e
  p e.message
end
# (what it wrote to: a StringIO is a value, so `io` here has none of it)
io = gz.finish
p gz.closed?, io.closed?
data = io.string
p data.b[0, 8], Zlib.gunzip(data), data.b[-4..].unpack1("V")

r = Zlib::GzipReader.new(StringIO.new(data))
p r.orig_name, r.comment, r.mtime.to_i, r.gets, r.read(4), r.eof?, r.readlines.size, r.eof?
p Zlib::GzipReader.new(StringIO.new(data)).map(&:size), Zlib::GzipReader.wrap(StringIO.new(data)) { |g| g.read.bytesize }
begin
  Zlib::GzipReader.new(StringIO.new("plain text"))
rescue Zlib::GzipFile::Error => e
  p e.message
end

class Pieces
  def initialize(parts) = @parts = parts

  def each(&block)
    @writer = block
    gzip = Zlib::GzipWriter.new(self)
    gzip.mtime = 1
    @parts.each do |part|
      gzip.write(part)
      gzip.flush
    end
  ensure
    gzip.finish
  end

  def write(data) = @writer.call(data)
end
out = []
Pieces.new(["one " * 100, "two " * 100]).each { |s| out << s }
p out.size > 2, out.join.bytesize < 200, Zlib.gunzip(out.join) == "one " * 100 + "two " * 100

Dir.mktmpdir do |dir|
  path = File.join(dir, "a.gz")
  Zlib::GzipWriter.open(path) { |g| g.write("in a file\n" * 3) }
  p Zlib::GzipReader.open(path) { |g| g.each_line.to_a }, Zlib::GzipReader.open(path, &:read)
end

class Names < Array
  def shout = map(&:upcase)
end
class Few < Names; end
names = Names.new
names << "a" << "b"
p Few.new(names).shout, Few.new(names).class, Array.new(names)

# (as Active Support's SafeBuffer: its to_s is itself)
class Buffer < String
  def to_s = self
end
p Zlib.gunzip(Zlib.gzip(Buffer.new("safe"))), Zlib.crc32(Buffer.new("safe")), Zlib::GzipWriter.new(StringIO.new).write(Buffer.new("safe"))
