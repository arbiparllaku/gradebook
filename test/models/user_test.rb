require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "valid student" do
    assert Student.new(name: "Sam", surname: "Lee", email: "sam@example.com", password: "Secret123").valid?
  end

  test "requires name, surname, email and password" do
    s = Student.new
    assert_not s.valid?
    %i[name surname email password].each { |attr| assert s.errors[attr].any?, "#{attr} should be required" }
  end

  test "name and surname max 30 each and 50 together" do
    s = Student.new(name: "a" * 31, surname: "b", email: "x@example.com", password: "Secret123")
    assert_not s.valid?
    assert s.errors[:name].any?
    s = Student.new(name: "a" * 30, surname: "b" * 21, email: "x@example.com", password: "Secret123")
    assert_not s.valid?
    assert_includes s.errors[:base].join, "50"
  end

  test "email format" do
    %w[plain no@tld @example.com a@b.c].each do |bad|
      s = Student.new(name: "A", surname: "B", email: bad, password: "Secret123")
      assert_not s.valid?, "#{bad} should be invalid"
    end
  end

  test "password strength" do
    %w[short1A alllowercase1 ALLUPPER1 NoDigitsHere].each do |bad|
      s = Student.new(name: "A", surname: "B", email: "a@example.com", password: bad)
      assert_not s.valid?, "#{bad} should be rejected"
    end
  end

  test "email unique across students and the instructor (case-insensitive)" do
    create_instructor(email: "same@example.com")
    s = Student.new(name: "A", surname: "B", email: "SAME@example.com", password: "Secret123")
    assert_not s.valid?
    assert s.errors[:email].any?
  end
end
