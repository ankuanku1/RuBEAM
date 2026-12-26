# enum: predicates, `!`, scopes, defaults, prefix and suffix, validation,
# conflicts, inheritance, a concern's, and what's stored
require "active_record"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define do
  create_table :tasks do |t|
    t.string :title, :type
    t.integer :status, default: 0
    t.string :level
    t.integer :role, default: 0
    t.integer :phase
    t.integer :size
  end
end

module Role
  extend ActiveSupport::Concern
  included { enum :role, %i[ member administrator bot ] }
  def boss? = administrator? || bot?
end

class Task < ActiveRecord::Base
  include Role
  enum :status, %i[ pending processing completed failed ], default: :pending
  enum :level, %w[ low mid high ].index_by(&:itself), prefix: true
  enum :phase, { "in progress" => 1, done: 5 }, suffix: :phase
  enum :size, { small: 1, large: 2 }, validate: { allow_nil: true }, scopes: false, instance_methods: false

  scope :running, -> { where(status: %i[ pending processing ]) }

  # (the enum's own is under it)
  def failed? = super && title != "forgiven"
  def stopped? = completed? || failed?
end

class Chore < Task
end

p Task.statuses, Task.levels, Task.defined_enums.keys, Chore.defined_enums.keys, Chore.statuses["failed"]
t = Task.create!(title: "a")
p t.status, t.pending?, t.failed?, t.stopped?, t.role, t.boss?, t.level, t.level_low?
t.failed!
p t.status, t.failed?, t.stopped?, t.reload.status, t.status_before_type_cast
t.title = "forgiven"
p t.failed?
t.status = :completed
p t.status, t.status_changed?, t.status_change, t.completed?
t.status = 1
p t.status
t.update!(level: "high", role: "bot", phase: "in progress")
p t.level_high?, t.boss?, t.in_progress_phase?, t.respond_to?(:"in progress_phase?"), t.done_phase?, t.attributes

c = Chore.create!(title: "b", status: :failed, level: :mid)
p c.failed?, c.level_mid?, Chore.failed.map(&:title), Chore.not_failed.to_a
p Task.processing.pluck(:title), Task.not_processing.pluck(:title), Task.running.count, Task.level_high.count
p Task.where(status: "failed").to_sql, Task.not_failed.to_sql, Task.where(status: [:failed, 1]).order(:id).pluck(:title, :status)
p Task.failed.new.status, Task.group(:status).count, Task.where.not(level: :low).order(:level).pluck(:level)
p Task.find_by(status: :failed)&.title, Task.pending.create!(title: "c").pending?

puts Chore.failed.to_sql, Chore.not_failed.to_sql, Chore.running.to_sql, Chore.all.not_failed.to_sql

t.size = :huge
p t.valid?, t.errors.full_messages, Task.new(size: "large").valid?, Task.new.respond_to?(:small?)
class Fails
  def self.show
    yield
  rescue ArgumentError, ActiveRecord::ActiveRecordError => e
    puts "#{e.class}: #{e.message}"
  end
end
Fails.show { Task.new(status: :nope) }
Fails.show { Task.enum :role, %i[ save other ] }
Fails.show { Task.enum :kind, [] }
Fails.show { Task.enum :kind, %i[ a b ], _prefix: true }
Fails.show { Task.enum :role, %i[ failed all ] }
