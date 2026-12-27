# Active Job's railtie with Active Record's: jobs enqueued in a transaction wait
# for it (enqueue_after_transaction_commit), one by one and with perform_all_later;
# and a mixin given in a hook within a hook, and in to_prepare
require "rails"
require "action_controller/railtie"
require "active_record/railtie"
require "active_job/railtie"

module Loud
  def speak(x) = super + "!"
end

module Voice
  class << self
    def speak(x) = "voice #{x}"
  end
end

module Tagged
  def tag = "tagged #{self.class.name}"
end

module Extras
  class Engine < Rails::Railtie
    initializer "extras.jobs" do
      ActiveSupport.on_load(:active_job) do
        ActiveSupport.on_load(:active_record) do
          ActiveJob::Base.include Tagged
        end
      end
    end

    initializer "extras.voice" do |app|
      app.config.to_prepare do
        Voice.singleton_class.prepend(Loud)
      end
    end
  end
end

class JobsApp < Rails::Application
  config.eager_load = false
  config.enable_reloading = false
  config.logger = Logger.new(IO::NULL)
  config.secret_key_base = "x" * 64
  config.active_job.queue_adapter = :inline
  config.active_record.maintain_test_schema = false
end

ENV["DATABASE_URL"] = "sqlite3::memory:"
Rails.application.initialize!

ActiveRecord::Base.establish_connection("sqlite3::memory:")
ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define { create_table(:notes) { |t| t.string :text } }
class Note < ActiveRecord::Base; end

class NowJob < ActiveJob::Base
  def perform(x) = puts("now #{x}, #{Note.count} notes, open: #{Note.connection.transaction_open?}")
end

class LaterJob < ActiveJob::Base
  self.enqueue_after_transaction_commit = true
  def perform(x) = puts("later #{x}, #{Note.count} notes, open: #{Note.connection.transaction_open?}")
end

LaterJob.perform_later(0)
Note.transaction do
  Note.create!(text: "a")
  LaterJob.perform_later(1)
  NowJob.perform_later(2)
  ActiveJob.perform_all_later(LaterJob.new(3), NowJob.new(4), LaterJob.new(5))
  puts "end of the transaction"
end

Note.transaction do
  LaterJob.perform_later(6)
  raise ActiveRecord::Rollback
end

class PagesController < ActionController::Base; end

class ParamsJob < ActiveJob::Base
  def perform(params, at) = puts("#{params.class} #{params} #{at.inspect}")
end

given = ParamsJob.new(ActionController::Parameters.new(a: 1, b: 2).permit(:a), Date.new(2026, 1, 2)).serialize
p given["arguments"]
ActiveJob::Base.execute(given)

puts NowJob.new.tag, Voice.speak(1)
p ActiveJob::Base.enqueue_after_transaction_commit, ActiveJob::Base.include?(ActiveJob::EnqueueAfterTransactionCommit)
