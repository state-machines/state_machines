# frozen_string_literal: true

module StateMachines
  # Splits the arguments of an event query, e.g. <tt>can_park?</tt>, into its
  # requirements and the event arguments for the guards
  module EventArguments # :nodoc:
    private

    # Keywords are requirements, unless a leading Hash already gives those
    def split_requirements(args, kwargs)
      return [kwargs, args] unless args.first.is_a?(Hash)

      [args.first, kwargs.empty? ? args.drop(1) : [*args.drop(1), kwargs]]
    end
  end
end
