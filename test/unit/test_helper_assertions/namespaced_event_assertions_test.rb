# frozen_string_literal: true

require 'test_helper'
require 'delegate'

class NamespacedEventAssertionsTest < StateMachinesTest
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

  def setup
    @house = House.new
  end

  def test_can_transition_checks_the_event_of_the_given_machine
    assert_sm_can_transition(@house, :disable, machine_name: :alarm_state)
    assert_raises(Minitest::Assertion) { assert_sm_can_transition(@house, :enable, machine_name: :alarm_state) }
  end

  def test_cannot_transition_checks_the_event_of_the_given_machine
    assert_sm_cannot_transition(@house, :enable, machine_name: :alarm_state)
  end

  def test_can_transition_accepts_an_event_of_another_machine
    assert_sm_can_transition(@house, :disable_alarm)
  end

  def test_can_transition_accepts_the_namespace_as_machine_name
    assert_sm_can_transition(@house, :disable, machine_name: :alarm)
    assert_sm_cannot_transition(@house, :enable, machine_name: :alarm)
  end

  def test_can_transition_accepts_a_delegator
    assert_sm_can_transition(SimpleDelegator.new(@house), :enable)
  end

  def test_transition_fires_the_event_of_the_given_machine
    assert_sm_transition(@house, :disable, :off, machine_name: :alarm_state)
    assert_sm_transition(@house, :enable_alarm, :active, machine_name: :alarm_state)
    assert_sm_state(@house, :dark)
  end

  def test_event_triggers_fires_the_event_of_the_given_machine
    assert_sm_event_triggers(@house, :disable, :alarm_state)
  end

  def test_event_not_triggers_fires_the_event_of_the_given_machine
    @house.disable_alarm

    assert_raises(Minitest::Assertion) { refute_sm_event_triggers(@house, :enable, :alarm_state) }
  end

  def test_sync_execution_fires_the_event_of_the_given_machine
    assert_sm_sync_execution(@house, :disable, 'off', :alarm_state)
  end

  def test_immediate_execution_fires_the_event_of_the_given_machine
    assert_sm_immediate_execution(@house, :disable, :alarm_state)
  end
end
