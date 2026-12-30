# frozen_string_literal: true

require_relative 'options_validator'

module StateMachines
  # An event defines an action that transitions an attribute from one state to
  # another.  The state that an attribute is transitioned to depends on the
  # branches configured for the event.
  class Event
    include MatcherHelpers

    # The object instance variable holding the most recent refusal reason per
    # machine and event
    REFUSALS_VARIABLE = :@_state_machine_refusals

    # Serialises the creation and updates of an object's refusal reasons, so
    # that concurrent attempts on one object do not lose each other's reason
    REFUSALS_LOCK = Thread::Mutex.new

    class << self
      # Forgets every refusal reason recorded on the given object, e.g. when
      # it is copied or reloaded.
      #
      # @api private
      # @param object [Object] the object whose reasons are forgotten
      # @return [void]
      def clear_refusals(object)
        return if object.frozen? || !object.instance_variable_defined?(REFUSALS_VARIABLE)

        object.remove_instance_variable(REFUSALS_VARIABLE)
      end
    end

    # The state machine for which this event is defined
    attr_accessor :machine

    # The name of the event
    attr_reader :name

    # The fully-qualified name of the event, scoped by the machine's namespace
    attr_reader :qualified_name

    # The human-readable name for the event
    attr_writer :human_name

    # The list of branches that determine what state this event transitions
    # objects to when fired
    attr_reader :branches

    # A list of all of the states known to this event using the configured
    # branches/transitions as the source
    attr_reader :known_states

    # Creates a new event within the context of the given machine
    #
    # Configuration options:
    # * <tt>:human_name</tt> - The human-readable version of this event's name
    def initialize(machine, name, options = nil, human_name: nil, **extra_options) # :nodoc:
      # Handle both old hash style and new kwargs style for backward compatibility
      case options
      in Hash
        # Old style: initialize(machine, name, {human_name: 'Custom Name'})
        StateMachines::OptionsValidator.assert_valid_keys!(options, :human_name)
        human_name = options[:human_name]
      in nil
        # New style: initialize(machine, name, human_name: 'Custom Name')
        StateMachines::OptionsValidator.assert_valid_keys!(extra_options, :human_name) unless extra_options.empty?
      else
        # Handle unexpected options
        raise ArgumentError, "Unexpected positional argument in Event initialize: #{options.inspect}"
      end

      @machine = machine
      @name = name
      @qualified_name = machine.namespace ? :"#{name}_#{machine.namespace}" : name
      @human_name = human_name || @name.to_s.tr('_', ' ')
      reset

      # Output a warning if another event has a conflicting qualified name
      if (conflict = machine.owner_class.state_machines.detect { |_other_name, other_machine| other_machine != @machine && other_machine.events[qualified_name, :qualified_name] })
        _name, other_machine = conflict
        warn "Event #{qualified_name.inspect} for #{machine.name.inspect} is already defined in #{other_machine.name.inspect}"
      else
        add_actions
      end
    end

    # Creates a copy of this event in addition to the list of associated
    # branches to prevent conflicts across events within a class hierarchy.
    def initialize_copy(orig) # :nodoc:
      super
      @branches = @branches.dup
      @known_states = @known_states.dup
    end

    # Transforms the event name into a more human-readable format, such as
    # "turn on" instead of "turn_on"
    def human_name(klass = @machine.owner_class)
      @human_name.is_a?(Proc) ? @human_name.call(self, klass) : @human_name
    end

    # Evaluates the given block within the context of this event.  This simply
    # provides a DSL-like syntax for defining transitions.
    def context(&)
      instance_eval(&)
    end

    # Creates a new transition that determines what to change the current state
    # to when this event fires.
    #
    # Since this transition is being defined within an event context, you do
    # *not* need to specify the <tt>:on</tt> option for the transition.  For
    # example:
    #
    #  state_machine do
    #    event :ignite do
    #      transition :parked => :idling, :idling => same, :if => :seatbelt_on? # Transitions to :idling if seatbelt is on
    #      transition all => :parked, :unless => :seatbelt_on?                  # Transitions to :parked if seatbelt is off
    #    end
    #  end
    #
    # See StateMachines::Machine#transition for a description of the possible
    # configurations for defining transitions.
    #
    # Branch callbacks:
    # * <tt>:before</tt>, <tt>:around</tt>, <tt>:after</tt> - Callbacks that
    #   run only when this branch is the one selected, so its guards apply.
    #   Each takes what after_transition's +:do+ takes: a method name, an
    #   Array of them, or a Proc / Method.  They run closest to the state
    #   change: after the machine's before / around callbacks, in the order
    #   written, and (+:after+, on success only) before the machine's after
    #   callbacks.  See StateMachines::Branch#callbacks.
    #
    #   transition :parked => :idling, :after => :log_ignition
    #
    # These keys, and +:do+ (refused: use +:after+), are reserved: a state
    # named :after is written <tt>transition from: :after, to: :parked</tt>.
    def transition(options)
      raise ArgumentError, 'Must specify as least one transition requirement' if options.empty?
      raise ArgumentError, 'transition does not take do:; use after: (or before:/around:)' if options.key?(:do)

      # before: / after: / around: are this branch's callbacks, in the order
      # given; the keys are reserved, so they are never read as a state
      # select, not slice: the order the callbacks were written is their order
      given = options.select { |key, _| BRANCH_CALLBACK_TYPES.include?(key) } # rubocop:disable Style/HashSlice
      options = options.except(*BRANCH_CALLBACK_TYPES)
      # Callback keys are always callbacks.  Without any state requirement left
      # (only guards and/or callbacks), the transition reads as the old
      # `transition after: :x` (from a state named :after), so refuse it rather
      # than silently turning it into an all => all branch
      raise reserved_key_error(*given.first) if given.any? && (options.keys - NON_STATE_KEYS).empty?

      callbacks = given.map do |type, callables|
        assert_branch_callback!(type, callables)
        machine.branch_callback(type, callables)
      end

      # Only a certain subset of explicit options are allowed for transition
      # requirements
      StateMachines::OptionsValidator.assert_valid_keys!(options, :from, :to, :except_from, :except_to, :if, :unless, :if_state, :unless_state, :if_all_states, :unless_all_states, :if_any_state, :unless_any_state) if (options.keys - %i[from to on except_from except_to except_on if unless if_state unless_state if_all_states unless_all_states if_any_state unless_any_state]).empty?

      branches << branch = Branch.new(Branch.options_with_callbacks(options.merge(on: name), callbacks))
      @known_states |= branch.known_states
      branch
    end

    # Determines whether any transitions can be performed for this event based
    # on the current state of the given object.
    #
    # If the event can't be fired, then this will return false, otherwise true.
    #
    # *Note* that this will not take the object context into account.  Although
    # a transition may be possible based on the state machine definition,
    # object-specific behaviors (like validations) may prevent it from firing.
    # Event arguments may be given after the requirements, as in
    # <tt>transition_for</tt>, or on their own when there are no requirements:
    # <tt>can_fire?(object, :emergency_override)</tt> asks the same question
    # as firing the event with that argument.
    def can_fire?(object, *args, **kwargs)
      !transition_for(object, *args, **kwargs).nil?
    end

    # Finds and builds the next transition that can be performed on the given
    # object.  If no transitions can be made, then this will return nil.
    #
    # Valid requirement options:
    # * <tt>:from</tt> - One or more states being transitioned from.  If none
    #   are specified, then this will be the object's current state.
    # * <tt>:to</tt> - One or more states being transitioned to.  If none are
    #   specified, then this will match any to state.
    # * <tt>:guard</tt> - Whether to guard transitions with the if/unless
    #   conditionals defined for each one.  Default is true.
    #
    # Event arguments are passed to guard conditions if they accept multiple parameters.
    # They may follow a requirements hash, or be given on their own (with any
    # requirements as keywords), matching how the event itself is fired.
    def transition_for(object, *args, **kwargs)
      requirements, event_args = split_requirements(args, kwargs)
      StateMachines::OptionsValidator.assert_valid_keys!(requirements, :from, :to, :guard)
      # Leave the caller's hash alone: it is reused for the next event, which would take :from as custom
      requirements = { from: machine.states.match!(object).name }.merge(requirements) unless (custom_from_state = requirements.include?(:from))

      branches.each do |branch|
        next unless (match = branch.match(object, requirements, event_args))

        # Branch allows for the transition to occur
        from = requirements[:from]
        to = if match[:to].is_a?(LoopbackMatcher)
               from
             else
               values = requirements.include?(:to) ? [requirements[:to]].flatten : [from] | machine.states.map { |state| state.name }

               match[:to].filter(values).first
             end

        return Transition.new(object, machine, name, from, to, !custom_from_state, branch: branch)
      end

      # No transition matched
      nil
    end

    # Attempts to perform the next available transition on the given object.
    # If no transitions can be made, then this will return false, otherwise
    # the performed {StateMachines::Transition}.
    #
    # Any additional arguments are passed to the StateMachines::Transition#perform
    # instance method.
    #
    # The reason for a refusal is recorded on the object and can be read back
    # with {#refusal} (or the generated `*_refusal` helper).
    #
    # @return [StateMachines::Transition, false] the performed transition, or
    #   false if the event was refused
    # @see #refusal
    def fire(object, *event_args)
      machine.reset(object)

      transition = begin
        transition_for(object, {}, *event_args)
      rescue StandardError
        # A guard raised before this attempt had an outcome
        record_refusal(object, nil)
        raise
      end

      if transition
        transition.perform(*event_args)
      else
        record_refusal(object, refusal_without_transition(object))
        on_failure(object, *event_args)
        false
      end
    end

    # The reason the most recent attempt to fire this event on the given object
    # was refused.
    #
    # The reasons are:
    # - :no_transition - no transition is defined for the event from the
    #   object's current state
    # - :guard - a transition is defined from the current state, but its :if /
    #   :unless / state guards rejected it
    # - :halted - a before_transition or around_transition callback halted the
    #   transition
    # - :action_failed - the machine's action (e.g. save) did not succeed
    # - :contended - a concurrent transition held or moved the attribute
    #   first; only on machines that claim their transitions (see
    #   {StateMachines::Machine#claims_transitions?}), such as async mode
    #   machines of state_machines-async
    #
    # When the event was fired in parallel with others (see
    # {StateMachines::InstanceMethods#fire_events}), only the events that caused
    # the refusal carry a reason; the others read nil.  When the action failed
    # because an event attribute it performed was refused (see
    # {StateMachines::TransitionCollection#perform}), the event carries that
    # inner reason.
    #
    # The reason describes the most recent attempt *on the object*, whichever
    # caller made it: it is not tied to a caller.  When several threads or
    # fibers fire events on the same object concurrently, each should rely on
    # its own result - the bang method's {StateMachines::InvalidTransition#reason}
    # (or {StateMachines::Transition#refusal} of a transition it performed) -
    # rather than on this reader, which another caller may have overwritten.
    #
    # A frozen object records no reason, so this reads nil for it.  A copy
    # (+dup+ / +clone+) starts with no reasons, as it has made no attempt.
    #
    # @param object [Object] the object the event was fired on
    # @return [:no_transition, :guard, :halted, :action_failed, :contended, nil]
    #   the refusal reason, or nil if the most recent attempt succeeded, raised
    #   before an outcome, or none was made
    # @example
    #   vehicle.state     # => "idling"
    #   vehicle.ignite    # => false
    #   vehicle.class.state_machine.events[:ignite].refusal(vehicle) # => :no_transition
    #   vehicle.ignite_refusal                                       # => :no_transition
    def refusal(object)
      return if object.frozen?

      refusals = object.instance_variable_get(REFUSALS_VARIABLE)
      refusals && refusals[[machine.name, name]]
    end

    # Records the reason the event was refused on the given object, or clears
    # it when reason is nil.  Nothing is recorded on a frozen object.
    #
    # @param object [Object] the object the event was fired on
    # @param reason [Symbol, nil] the refusal reason (see {#refusal}), or nil
    #   to clear it
    # @return [void]
    def record_refusal(object, reason) # :nodoc:
      return if object.frozen?

      key = [machine.name, name]
      REFUSALS_LOCK.synchronize do
        refusals = object.instance_variable_get(REFUSALS_VARIABLE)
        if reason
          (refusals || object.instance_variable_set(REFUSALS_VARIABLE, {}))[key] = reason
        else
          refusals&.delete(key)
        end
      end
    end

    # Why no transition could be built for the object.  The conditions are not
    # evaluated again.
    #
    # @param object [Object] the object the event was fired on
    # @return [:guard, :no_transition] :guard when a branch matches the current
    #   state but its conditions rejected it, otherwise :no_transition
    def refusal_without_transition(object) # :nodoc:
      query = { from: machine.states.match!(object).name, guard: false }
      branches.any? { |branch| branch.matches?(object, query) } ? :guard : :no_transition
    end

    # Marks the object as invalid and runs any failure callbacks associated with
    # this event.  This should get called anytime this event fails to transition.
    def on_failure(object, *args)
      state = machine.states.match!(object)
      machine.invalidate(object, :state, :invalid_transition, [[:event, human_name(object.class)], [:state, state.human_name(object.class)]])

      transition = Transition.new(object, machine, name, state.name, state.name)
      transition.args = args if args.any?
      transition.run_callbacks(before: false)
    end

    # Resets back to the initial state of the event, with no branches / known
    # states associated.  This allows you to redefine an event in situations
    # where you either are re-using an existing state machine implementation
    # or are subclassing machines.
    def reset
      @branches = []
      @known_states = []
    end

    def draw(graph, options = {}, io = $stdout)
      machine.renderer.draw_event(self, graph, options, io)
    end

    # Generates a nicely formatted description of this event's contents.
    #
    # For example,
    #
    #   event = StateMachines::Event.new(machine, :park)
    #   event.transition all - :idling => :parked, :idling => same
    #   event   # => #<StateMachines::Event name=:park transitions=[all - :idling => :parked, :idling => same]>
    def inspect
      transitions = branches.flat_map do |branch|
        branch.state_requirements.map do |state_requirement|
          "#{state_requirement[:from].description} => #{state_requirement[:to].description}"
        end
      end.join(', ')

      "#<#{self.class} name=#{name.inspect} transitions=[#{transitions}]>"
    end

    protected

    # Add the various instance methods that can transition the object using
    # the current event
    def add_actions
      # Checks whether the event can be fired on the current object
      machine.define_helper(:instance, "can_#{qualified_name}?") do |machine, object, *args, **kwargs|
        machine.event(name).can_fire?(object, *args, **kwargs)
      end

      # Gets the next transition that would be performed if the event were
      # fired now
      machine.define_helper(:instance, "#{qualified_name}_transition") do |machine, object, *args, **kwargs|
        machine.event(name).transition_for(object, *args, **kwargs)
      end

      # Fires the event
      machine.define_helper(:instance, qualified_name) do |machine, object, *args, **kwargs|
        machine.event(name).fire(object, *args, **kwargs)
      end

      # Gets the reason the most recent attempt to fire the event was refused,
      # or nil if it succeeded
      machine.define_helper(:instance, "#{qualified_name}_refusal") do |machine, object|
        machine.event(name).refusal(object)
      end

      # Fires the event, raising an exception if it fails
      machine.define_helper(:instance, "#{qualified_name}!") do |machine, object, *args, **kwargs|
        object.send(qualified_name, *args, **kwargs) || raise(StateMachines::InvalidTransition.new(object, machine, name))
      end
    end
    # The keys of a transition's options that hold branch callbacks
    BRANCH_CALLBACK_TYPES = %i[before around after].freeze
    private_constant :BRANCH_CALLBACK_TYPES

    # Transition options that are not state requirements (the event and guards)
    NON_STATE_KEYS = %i[on except_on if unless if_state unless_state if_all_states unless_all_states if_any_state unless_any_state].freeze
    private_constant :NON_STATE_KEYS

    private

    # Splits a query's arguments into its requirements and the event
    # arguments for the guards. A leading Hash is the requirements, as it
    # has always been; anything else is an event argument, with any
    # requirements given as keywords.
    def split_requirements(args, kwargs)
      if args.first.is_a?(Hash)
        [args.first.merge(kwargs), args[1..] || []]
      else
        [kwargs, args]
      end
    end

    # Checks a branch callback's value by type only, so the outcome never
    # depends on which states exist or were declared first
    def assert_branch_callback!(type, callables)
      values = callables.is_a?(Array) ? callables : [callables]
      raise ArgumentError, "#{type}: needs at least one method name, Proc or Method" if values.empty?

      invalid = values.reject { |value| value.is_a?(Symbol) || value.is_a?(String) || value.is_a?(Proc) || value.is_a?(Method) }
      return if invalid.empty?

      raise ArgumentError, "#{type}: takes method names (Symbol/String), Procs or Methods, not #{invalid.first.inspect}"
    end

    def reserved_key_error(type, value)
      to = value.is_a?(Matcher) ? value.description : value.inspect
      ArgumentError.new("#{type}: is reserved in transition for a branch callback; " \
                        "to transition from a state named #{type.inspect}, write `transition from: #{type.inspect}, to: #{to}`")
    end
  end
end
