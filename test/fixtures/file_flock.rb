# File#flock between the files a program has open, and Pathname's file system methods
require "pathname"
require "tmpdir"

Dir.mktmpdir do |dir|
  path = File.join(dir, "lock")
  a = File.open(path, File::RDWR | File::CREAT, 0o644)
  b = File.open(path, "r")
  p a.flock(File::LOCK_EX | File::LOCK_NB), b.flock(File::LOCK_EX | File::LOCK_NB), b.flock(File::LOCK_SH | File::LOCK_NB)
  p a.flock(File::LOCK_EX), a.flock(File::LOCK_SH), b.flock(File::LOCK_SH), b.flock(File::LOCK_EX | File::LOCK_NB)
  p a.flock(File::LOCK_UN), b.flock(File::LOCK_EX)
  waiting = Thread.new { a.flock(File::LOCK_EX) }
  sleep 0.05
  p waiting.alive?
  b.close
  p waiting.value
  a.close
  p File.open(path) { |f| f.flock(File::LOCK_EX | File::LOCK_NB) }

  root = Pathname.new(dir)
  deep = root.join("a/b/c")
  p deep.mkpath.class, deep.directory?, deep.join("x").write("hi"), deep.join("x").open { |f| f.read }, deep.join("x").size?
  p deep.join("x").rename(deep.join("y")), deep.children.map { |c| c.basename.to_s }, deep.ftype
  p deep.join("y").unlink, deep.rmdir, root.join("a").rmtree.exist?
end
p Pathname.new("/a/b/c").ascend.map(&:to_s), Pathname.new("a/b").ascend.map(&:to_s), Pathname.new("/a/b").descend.map(&:to_s)
p Pathname.new("a/b.rb").sub("b", "c"), Pathname.new("a.rb").fnmatch?("*.rb"), Pathname.new("x.rb").sub(/x/) { |m| m.upcase }
