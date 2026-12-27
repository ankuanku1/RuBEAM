# A task done after a delay, by an executor (Active Job's :async adapter, for jobs
# with `wait:`). As in the pool, it works on copies of what its block names. Its
# value isn't kept: a task here is for what it does outside.
require "concurrent/executor/cached_thread_pool"

module Concurrent
  class ScheduledTask
    attr_reader :initial_delay

    def self.execute(delay, opts = {}, &task) = new(delay, opts, &task).execute

    def initialize(delay, opts = {}, &task)
      raise ArgumentError, "no block given" unless task
      raise ArgumentError, "delay must be greater than zero" if delay.to_f < 0

      @initial_delay = delay.to_f
      @args = opts.fetch(:args, [])
      @executor = opts[:executor]
      @task = task
      @timer = nil
    end

    def execute
      return self if @timer

      delay, args, task = @initial_delay, @args, @task
      executor = @executor || CachedThreadPool.new
      @timer = Thread.new do
        sleep delay
        executor.post(*args, &task)
      end
      self
    end

    def cancel
      waiting = @timer ? @timer.alive? : false
      @timer.kill if waiting
      waiting
    end
  end
end
