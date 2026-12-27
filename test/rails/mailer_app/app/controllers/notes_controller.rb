class NotesController < ActionController::Base
  skip_forgery_protection
  def index = render(layout: false)

  def create
    NoteMailer.fresh("From a request").deliver_now
    redirect_to notes_path
  end
end
