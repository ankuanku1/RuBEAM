# RuBEAM: `config.action_text.editor = :trix` requires the editor by its name at
# run time; a program's files are compiled with it, so Action Text's own is
# loaded here. (Another gem's is loaded by the gem: lexxy's engine does.)
require "action_text/editor"
require "action_text/editor/trix_editor"
