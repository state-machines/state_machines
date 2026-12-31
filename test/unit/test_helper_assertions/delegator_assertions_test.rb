# frozen_string_literal: true

require 'test_helper'
require 'delegate'

class DelegatorAssertionsTest < StateMachinesTest
  class House
    state_machine :state, initial: :dark do
      event :enable do
        transition dark: :lit
      end
    end

    state_machine :alarm_state, initial: :active, namespace: 'alarm' do
      event :enable do
        transition off: :active
      end

      event :disable do
        transition active: :off
      end
    end
  end

  class Decorator < DelegateClass(House)
  end

  def setup
    @house = Decorator.new(SimpleDelegator.new(House.new))
  end

  def test_can_and_cannot_transition
    assert_sm_can_transition(@house, :disable, machine_name: :alarm_state)
    assert_sm_cannot_transition(@house, :enable, machine_name: :alarm_state)
  end

  def test_transition
    assert_sm_transition(@house, :disable, :off, machine_name: :alarm_state)
  end

  def test_event_triggers
    assert_sm_event_triggers(@house, :disable, :alarm_state)
    refute_sm_event_triggers(@house, :disable, :alarm_state)
  end

  def test_event_not_triggers_fails_when_the_state_changes
    assert_raises(Minitest::Assertion) { refute_sm_event_triggers(@house, :disable, :alarm_state) }
  end

  def test_event_triggers_defines_no_machine
    assert_sm_event_triggers(@house, :disable, :alarm_state)

    refute_respond_to Decorator, :state_machines
    assert_raises(ArgumentError) { assert_sm_event_triggers(@house, :disable, :missing) }
    assert_equal %i[state alarm_state], House.state_machines.keys
  end

  def test_sync_and_immediate_execution
    assert_sm_sync_execution(@house, :disable, 'off', :alarm_state)
    assert_sm_immediate_execution(@house, :enable, :alarm_state)
  end

  def test_refusals
    assert_sm_refused(@house, :enable, :no_transition, machine_name: :alarm_state)
    assert_sm_refusal(@house, :enable, :no_transition, machine_name: :alarm_state)
    assert_raises(Minitest::Assertion) { refute_sm_refusal(@house, :enable, machine_name: :alarm_state) }
    assert_sm_raises_refusal(@house, :enable, :no_transition, machine_name: :alarm_state)
  end

  def test_triggers_event
    assert_sm_triggers_event(@house, :disable, machine_name: :alarm_state) { @house.disable_alarm }
  end
end
