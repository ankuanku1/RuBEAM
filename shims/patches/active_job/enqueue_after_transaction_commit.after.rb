# RuBEAM: Rails puts these methods before ActiveJob's own as the module is
# included, with `ActiveJob.singleton_class.prepend` in its `included`. Classes
# are complete once compiled, so it's said here. (A job class that doesn't ask
# to wait for the transaction is enqueued by them at once, as without them.)
module ActiveJob
  class << self
    prepend EnqueueAfterTransactionCommit::ActiveJobMethods
  end

  module EnqueueAfterTransactionCommit
    class << self
      def included(base)
      end
    end
  end
end
