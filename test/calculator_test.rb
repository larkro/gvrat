ENV["RACK_ENV"] = "test"
require "minitest/autorun"
require_relative "../app"

class CalculatorTest < Minitest::Test
  def calculator(progress: 100, units: "miles", pace: nil)
    DistanceCalculator.new(current_progress: progress, units: units, daily_pace: pace)
  end

  def test_miles_and_kilometers_left
    assert_in_delta 578, calculator.miles_left
    assert_in_delta 578 * 1.609, calculator.km_left
  end

  def test_days_left_uses_the_daily_pace
    assert_in_delta 578 / 5.0, calculator(pace: 5).days_left
    assert_in_delta 578 / 20.0, calculator(pace: 20).days_left
  end

  def test_a_blank_or_zero_pace_falls_back_to_the_average
    average = 578 / DistanceCalculator::AVERAGE_DAILY_DISTANCE.to_f
    assert_in_delta average, calculator(pace: nil).days_left
    assert_in_delta average, calculator(pace: 0).days_left
  end

  def test_days_left_in_kilometers
    assert_in_delta 578 * 1.609 / 20, calculator(units: "km", pace: 20).days_left
  end

  def test_completion_date_is_whole_days_from_now
    date = calculator(pace: 20).completion_date
    assert_in_delta Time.now + 28 * 86_400, date, 5
  end
end
