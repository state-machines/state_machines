# frozen_string_literal: true

require 'test_helper'

class StateContextProxyTest < StateMachinesTest
  def setup
    @klass = Class.new(Validateable)
    machine = StateMachines::Machine.new(@klass, initial: :parked)
    state = machine.state :parked

    @state_context = StateMachines::StateContext.new(state)
  end

  def test_should_call_class_with_same_arguments
    options = {}
    validation = @state_context.validate(:name, options)

    assert_equal [:name, options], validation
  end

  def test_should_pass_keyword_arguments_through_to_class
    @klass.define_singleton_method(:validate_with_keywords) { |*args, **options| [args, options.keys] }

    result = @state_context.validate_with_keywords(:name, { within: 1..5 }, message: 'is missing')

    assert_equal [[:name, { within: 1..5 }], %i[message if]], result
  end

  def test_should_pass_condition_as_keyword_without_other_options
    @klass.define_singleton_method(:validate_with_keywords) { |*args, **options| [args, options.keys] }

    assert_equal [[:name], [:if]], @state_context.validate_with_keywords(:name)
  end

  def test_should_pass_block_through_to_class
    options = {}
    proxy_block = -> {}
    validation = @state_context.validate(:name, options, &proxy_block)

    assert_equal [:name, options, proxy_block], validation
  end
end
