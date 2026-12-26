# a file's permissions: given as it's made, asked and changed; File::EXCL
require "fileutils"
require "pathname"
require "tmpdir"

Dir.mktmpdir do |dir|
  key = Pathname.new(dir).join("tmp/secret.txt")
  FileUtils.mkdir_p(key.dirname)
  p File.binwrite(key, "abc", perm: 0o600), File.stat(key).mode.to_s(8), (File.stat(key).mode & 0o077).zero?
  p File.chmod(0o644, key), File.stat(key.to_s).mode.to_s(8), key.stat.mode.to_s(8)
  p key.chmod(0o600), File.stat(key).mode.to_s(8), File.binread(key)
  # (a file that's there keeps its own)
  p File.write(key, "defg", perm: 0o666), File.stat(key).mode.to_s(8), key.read

  other = File.join(dir, "other")
  File.open(other, File::WRONLY | File::CREAT | File::EXCL, 0o640) { |f| f.write("x") }
  p File.read(other), File.stat(other).mode.to_s(8)
  begin
    File.open(Pathname.new(other), File::WRONLY | File::CREAT | File::EXCL, 0o600) { |f| f.write("y") }
  rescue Errno::EEXIST => e
    p e.class, File.read(other)
  end
  File.open(other, "w", 0o600) { |f| f << "z" }
  File.open(other, File::WRONLY | File::APPEND) { |f| f << "+" }
  File.open(File.join(dir, "third"), "w", perm: 0o600) { |f| f << "3" }
  p File.read(other), File.stat(other).mode.to_s(8), File.stat(File.join(dir, "third")).mode.to_s(8)
  begin
    File.chmod(0o600, File.join(dir, "none"))
  rescue SystemCallError => e
    p e.class
  end
end

Dir.mktmpdir do |dir|
  f = File.join(dir, "log")
  File.write(f, "one\n")
  File.write(f, "two\n", mode: "a")
  p File.read(f), File.write(f, "ONE", 0), File.read(f), File.write(f, 12), File.read(f)
  File.open(f, mode: "a") { |io| io << "3" }
  s = File.stat(f)
  p s.size, s.file?, s.directory?, s.ftype, s.zero?, s.size?, s.mtime == File.mtime(f), s.nlink, s.uid == File.stat(dir).uid, File.stat(dir).ftype
  p File::Stat.new(f).size, File.lstat(f).symlink?, File.stat(f) == s
  begin
    File.stat(File.join(dir, "none"))
  rescue Errno::ENOENT => e
    p e.message.sub(dir, "")
  end
end
p Gem.win_platform?
