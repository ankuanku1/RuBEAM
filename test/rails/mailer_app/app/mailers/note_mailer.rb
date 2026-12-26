class NoteMailer < ActionMailer::Base
  def fresh(title)
    @title = title
    headers["X-Url"] = notes_url
    mail(to: "you@example.test", subject: title)
  end

  def wrong = mail(to: "x@example.test", subject: note_path(1), body: "")
end
