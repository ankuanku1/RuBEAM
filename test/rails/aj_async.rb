# the :async adapter, which an application that names none has: jobs run in a pool of
# threads, at once or after a while, also those a thread that has ended enqueued
require "active_job"
ActiveJob::Base.logger = nil

DONE = Queue.new

class NoteJob < ActiveJob::Base
  retry_on(ArgumentError, wait: 0.05, attempts: 3) { |job, e| DONE << [:gave_up, job.executions, e.message] }

  def perform(name, fail: false)
    raise ArgumentError, "no #{name}" if fail
    DONE << [name, executions, provider_job_id.nil?]
  end
end

p ActiveJob::Base.queue_adapter_name, ActiveJob::Base.queue_adapter.class
job = NoteJob.perform_later("now")
p job.successfully_enqueued?, job.provider_job_id.size, DONE.pop

NoteJob.set(wait: 0.3).perform_later("later")
NoteJob.perform_later("sooner")
p DONE.pop, DONE.pop

Thread.new { NoteJob.set(wait: 0.1).perform_later("from a thread") }.join
p DONE.pop

NoteJob.perform_later("ann", fail: true)
p DONE.pop

20.times { |i| NoteJob.perform_later(i) }
p 20.times.map { DONE.pop.first }.sort

adapter = ActiveJob::QueueAdapters::AsyncAdapter.new(max_threads: 2)
class CountJob < ActiveJob::Base
  def perform(n) = (sleep(0.02); DONE << n)
end
CountJob.queue_adapter = adapter
4.times { |i| CountJob.perform_later(i) }
adapter.shutdown
p DONE.size, 4.times.map { DONE.pop }.sort

adapter = ActiveJob::QueueAdapters::AsyncAdapter.new
adapter.immediate = true
CountJob.queue_adapter = adapter
CountJob.set(wait: 60).perform_later(9)
p DONE.size, DONE.pop

task = Concurrent::ScheduledTask.execute(0.05, args: [1]) { |x| DONE << [:task, x] }
p DONE.pop, task.cancel
task = Concurrent::ScheduledTask.execute(5) { DONE << :never }
p task.cancel, DONE.empty?
