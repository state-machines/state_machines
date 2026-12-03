# frozen_string_literal: true

require 'test_helper'

class StateWithIntegrationIgnoringMethodConflictsTest < StateMachinesTest
  module Custom
    include StateMachines::Integrations::Base

    def ignore_method_conflict?(method)
      method == 'parked?'
    end
  end

  def setup
    StateMachines::Integrations.register(StateWithIntegrationIgnoringMethodConflictsTest::Custom)

    @original_stderr = $stderr
    $stderr = StringIO.new

    @superclass = Class.new do
      def parked?
        true
      end

      def idling?
        true
      end
    end
    @klass = Class.new(@superclass)
    @machine = StateMachines::Machine.new(@klass, integration: :custom)
    @machine.state :parked, :idling
    @object = @klass.new
  end

  def teardown
    $stderr = @original_stderr
    StateMachines::Integrations.reset
  end

  def test_should_not_warn_about_ignored_conflict
    refute_match(/"parked\?"/, $stderr.string)
  end

  def test_should_warn_about_other_conflicts
    assert_match(/Instance method "idling\?" is already defined in #<Class:.*>/, $stderr.string)
  end

  def test_should_not_override_ignored_predicate
    assert_predicate @object, :parked?
  end
end
