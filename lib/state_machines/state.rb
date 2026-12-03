# frozen_string_literal: true

require_relative 'options_validator'

module StateMachines
  # A state defines a value that an attribute can be in after being transitioned
  # 0 or more times.  States can represent a value of any type in Ruby, though
  # the most common (and default) type is String.
  #
  # In addition to defining the machine's value, a state can also define a
  # behavioral context for an object when that object is in the state.  See
  # StateMachines::Machine#state for more information about how state-driven
  # behavior can be utilized.
  class State
    # The state machine for which this state is defined
    attr_reader :machine

    # The unique identifier for the state used in event and callback definitions
    attr_reader :name

    # The fully-qualified identifier for the state, scoped by the machine's
    # namespace
    attr_reader :qualified_name

    # The human-readable name for the state
    attr_writer :human_name

    # The value that is written to a machine's attribute when an object
    # transitions into this state
    attr_writer :value

    # Whether this state's value should be cached after being evaluated
    attr_accessor :cache

    # Whether or not this state is the initial state to use for new objects
    attr_accessor :initial
    alias initial? initial

    # A custom lambda block for determining whether a given value matches this
    # state
    attr_accessor :matcher

    # Creates a new state within the context of the given machine.
    #
    # Configuration options:
    # * <tt>:initial</tt> - Whether this state is the beginning state for the
    #   machine. Default is false.
    # * <tt>:value</tt> - The value to store when an object transitions to this
    #   state.  Default is the name (stringified).
    # * <tt>:cache</tt> - If a dynamic value (via a lambda block) is being used,
    #   then setting this to true will cache the evaluated result
    # * <tt>:if</tt> - Determines whether a value matches this state
    #   (e.g. :value => lambda {Time.now}, :if => lambda {|state| !state.nil?}).
    #   By default, the configured value is matched.
    # * <tt>:human_name</tt> - The human-readable version of this state's name
    def initialize(machine, name, options = nil, initial: false, value: :__not_provided__, cache: nil, if: nil, human_name: nil, **extra_options) # :nodoc:
      # Handle both old hash style and new kwargs style for backward compatibility
      case options
      in Hash
        # Old style: initialize(machine, name, {initial: true, value: 'foo'})
        StateMachines::OptionsValidator.assert_valid_keys!(options, :initial, :value, :cache, :if, :human_name)
        initial = options.fetch(:initial, false)
        value = options.include?(:value) ? options[:value] : :__not_provided__
        cache = options[:cache]
        if_condition = options[:if]
        human_name = options[:human_name]
      in nil
        # New style: initialize(machine, name, initial: true, value: 'foo')
        StateMachines::OptionsValidator.assert_valid_keys!(extra_options, :initial, :value, :cache, :if, :human_name) unless extra_options.empty?
        if_condition = binding.local_variable_get(:if) # 'if' is a keyword, need special handling
      else
        # Handle unexpected options
        raise ArgumentError, "Unexpected positional argument in State initialize: #{options.inspect}"
      end

      @machine = machine
      @name = name
      @qualified_name = name && machine.namespace ? :"#{machine.namespace}_#{name}" : name
      @human_name = human_name || (@name ? @name.to_s.tr('_', ' ') : 'nil')
      @value = value == :__not_provided__ ? name&.to_s : value
      @cache = cache
      @matcher = if_condition
      @initial = initial == true
      @context = StateContext.new(self)

      return unless name

      conflicting_machines = machine.owner_class.state_machines.select do |_other_name, other_machine|
        other_machine != machine && other_machine.states[qualified_name, :qualified_name]
      end

      # Output a warning if another machine has a conflicting qualified name
      # for a different attribute
      if (conflict = conflicting_machines.detect do |_other_name, other_machine|
        other_machine.attribute != machine.attribute
      end)
        _name, other_machine = conflict
        warn "State #{qualified_name.inspect} for #{machine.name.inspect} is already defined in #{other_machine.name.inspect}"
      elsif conflicting_machines.empty?
        # Only bother adding predicates when another machine for the same
        # attribute hasn't already done so
        add_predicate
      end
    end

    # Creates a copy of this state, excluding the context to prevent conflicts
    # across different machines.
    def initialize_copy(orig) # :nodoc:
      super
      @context = StateContext.new(self)
    end

    def machine=(machine)
      @machine = machine
      @context = StateContext.new(self)
    end

    # Determines whether there are any states that can be transitioned to from
    # this state.  If there are none, then this state is considered *final*.
    # Any objects in a final state will remain so forever given the current
    # machine's definition.
    def final?
      machine.events.none? do |event|
        event.branches.any? do |branch|
          branch.state_requirements.any? do |requirement|
            requirement[:from].matches?(name) && !requirement[:to].matches?(name, from: name)
          end
        end
      end
    end

    # Transforms the state name into a more human-readable format, such as
    # "first gear" instead of "first_gear"
    def human_name(klass = @machine.owner_class)
      @human_name.is_a?(Proc) ? @human_name.call(self, klass) : @human_name
    end

    # Generates a human-readable description of this state's name / value:
    #
    # For example,
    #
    #   State.new(machine, :parked).description                               # => "parked"
    #   State.new(machine, :parked, :value => :parked).description            # => "parked"
    #   State.new(machine, :parked, :value => nil).description                # => "parked (nil)"
    #   State.new(machine, :parked, :value => 1).description                  # => "parked (1)"
    #   State.new(machine, :parked, :value => lambda {Time.now}).description  # => "parked (*)
    #
    # Configuration options:
    # * <tt>:human_name</tt> - Whether to use this state's human name in the
    #   description or just the internal name
    def description(options = {})
      label = options[:human_name] ? human_name : name
      description = +(label ? label.to_s : label.inspect)
      description << " (#{@value.is_a?(Proc) ? '*' : @value.inspect})" unless name.to_s == @value.to_s
      description
    end

    # The value that represents this state.  This will optionally evaluate the
    # original block if it's a lambda block.  Otherwise, the static value is
    # returned.
    #
    # For example,
    #
    #   State.new(machine, :parked, :value => 1).value                        # => 1
    #   State.new(machine, :parked, :value => lambda {Time.now}).value        # => Tue Jan 01 00:00:00 UTC 2008
    #   State.new(machine, :parked, :value => lambda {Time.now}).value(false) # => <Proc:0xb6ea7ca0@...>
    def value(eval = true)
      if @value.is_a?(Proc) && eval
        if cache_value?
          @value = @value.call
          machine.states.update(self)
          @value
        else
          @value.call
        end
      else
        @value
      end
    end

    # Determines whether this state matches the given value.  If no matcher is
    # configured, then this will check whether the values are equivalent.
    # Otherwise, the matcher will determine the result.
    #
    # For example,
    #
    #   # Without a matcher
    #   state = State.new(machine, :parked, :value => 1)
    #   state.matches?(1)           # => true
    #   state.matches?(2)           # => false
    #
    #   # With a matcher
    #   state = State.new(machine, :parked, :value => lambda {Time.now}, :if => lambda {|value| !value.nil?})
    #   state.matches?(nil)         # => false
    #   state.matches?(Time.now)    # => true
    def matches?(other_value)
      matcher ? matcher.call(other_value) : other_value == value
    end

    # Defines a context for the state which will be enabled on instances of
    # the owner class when the machine is in this state.
    #
    # This can be called multiple times.  Each time a new context is created,
    # a new module will be included in the owner class.
    def context(&)
      # Include the context
      context = @context
      machine.owner_class.class_eval { include context }

      # Evaluate the method definitions and track which ones were added
      old_methods = context_methods
      context.class_eval(&)
      new_methods = context_methods.to_a.reject { |(name, method)| old_methods[name] == method }

      # Alias new methods so that the only execute when the object is in this
      # state.  define_method, not a def in evaluated source: the methods are
      # the user's, under any name Ruby allows (:"do it", :[], :+).
      machine_name = machine.name
      state_name = name
      new_methods.each do |(method_name, _method)|
        context_name = context_name_for(method_name)
        visibility = if context.private_method_defined?(method_name) then :private
                     elsif context.protected_method_defined?(method_name) then :protected
                     end
        context.send(:alias_method, context_name, method_name)
        context.send(:define_method, method_name) do |*args, **kwargs, &block|
          state = self.class.state_machine(machine_name).states.fetch(state_name)
          # Out of state: hand over to whatever is defined above this context,
          # decided up front rather than by rescuing a NoMethodError, which
          # could come from deeper in the stack (another receiver)
          fallback = lambda do
            return super(*args, **kwargs, &block) if StateMachines::State.fallback?(self, context, method_name)

            raise state.invalid_context(self, method_name, args: args, kwargs: kwargs)
          end
          state.call(self, context_name, args: args, kwargs: kwargs, method_name: method_name, method_missing: fallback, &block)
        end
        context.send(visibility, method_name) if visibility
      end

      true
    end

    # The list of methods that have been defined in this state's context
    def context_methods
      # Private ones too: they are as state-specific as public ones, and an
      # unwrapped private method would run its state body in every state
      (@context.instance_methods + @context.private_instance_methods).to_h do |name|
        [name.to_sym, @context.instance_method(name)]
      end
    end

    # Calls a method defined in this state's context on the given object.  All
    # arguments and any block will be passed into the method defined.
    #
    # If the object is not in this state and no other definition handles the
    # call, StateMachines::InvalidContext (a NoMethodError) is raised.
    #
    # The method's own arguments come in +args+ and +kwargs+, kept apart from
    # the dispatch options so that no argument of the method can be mistaken
    # for one:
    # * <tt>:method_missing</tt> - Called instead when the object is not in this
    #   state (e.g. to dispatch to the superclass); its errors propagate as
    #   they are.  Without one, the call raises InvalidContext.
    # * <tt>:method_name</tt> - The name reported when no state handles the call
    def call(object, method, args: [], kwargs: {}, method_missing: nil, method_name: method, &)
      # include_all: the aliased context method keeps a protected original's
      # visibility, and respond_to? alone would not see it
      if machine.states.match!(object) == self && object.respond_to?(method, true)
        object.send(method, *args, **kwargs, &)
      elsif method_missing
        method_missing.call
      else
        raise invalid_context(object, method_name, args: args, kwargs: kwargs)
      end
    end

    # The InvalidContext for calling +method_name+ on +object+ outside this
    # state.  Its args are what NoMethodError#args would hold: the positional
    # arguments, then the keywords as a Hash when any were given.
    def invalid_context(object, method_name, args: [], kwargs: {}) # :nodoc:
      current = machine.states.match!(object)
      InvalidContext.new(object,
                         "State #{current.name.inspect} for #{machine.name.inspect} is not a valid context for calling ##{method_name}",
                         method_name, kwargs.empty? ? args : [*args, kwargs])
    end

    # Whether a call to +method_name+ that leaves +context+ (a state context
    # module) has somewhere to go: a definition above that context in the
    # object's lookup chain (another state's context, an ancestor, a
    # singleton extension), or a method_missing that claims it through
    # respond_to_missing?.
    def self.fallback?(object, context, method_name) # :nodoc:
      # Kernel#method, in case the object overrides #method (e.g. a request)
      method = Kernel.instance_method(:method).bind_call(object, method_name)
      method = method.super_method until method.nil? || method.owner == context
      !method&.super_method.nil? || object.send(:respond_to_missing?, method_name, true)
    end

    def draw(graph, options = {}, io = $stdout)
      machine.renderer.draw_state(self, graph, options, io)
    end

    # Generates a nicely formatted description of this state's contents.
    #
    # For example,
    #
    #   state = StateMachines::State.new(machine, :parked, :value => 1, :initial => true)
    #   state   # => #<StateMachines::State name=:parked value=1 initial=true context=[]>
    def inspect
      attributes = [[:name, name], [:value, @value], [:initial, initial?]]
      "#<#{self.class} #{attributes.map { |attr, value| "#{attr}=#{value.inspect}" } * ' '}>"
    end

    private

    # Should the value be cached after it's evaluated for the first time?
    def cache_value?
      @cache
    end

    # Adds a predicate method to the owner class so long as a name has
    # actually been configured for the state
    def add_predicate
      predicate_method = "#{qualified_name}?"

      if (conflicting_ancestor = machine.send(:owner_class_ancestor_has_method?, :instance, predicate_method))
        warn_about_method_conflict(predicate_method, conflicting_ancestor)
      elsif machine.send(:owner_class_has_method?, :instance, predicate_method)
        warn_about_method_conflict(predicate_method, machine.owner_class)
      else
        machine.define_helper(:instance, predicate_method) do |machine, object|
          machine.states.matches?(object, name)
        end
      end
    end

    # Generates the name of the method containing the actual implementation
    def context_name_for(method)
      :"__#{machine.name}_#{name}_#{method}_#{@context.object_id}__"
    end

    def warn_about_method_conflict(method, defined_in)
      return if StateMachines::Machine.ignore_method_conflicts || machine.send(:ignore_method_conflict?, method)

      warn machine.send(:method_conflict_message, :instance, method, defined_in)
    end
  end
end
