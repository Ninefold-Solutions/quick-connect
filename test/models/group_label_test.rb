require "test_helper"

class GroupLabelTest < ActiveSupport::TestCase
  setup do
    @account = accounts(:hansika)
    ActsAsTenant.current_tenant = @account
  end

  test "creates a group label with the default color" do
    group_label = GroupLabel.create!(name: "Priority")

    assert_equal "gray", group_label.color
    assert_equal @account, group_label.account
  end

  test "does not allow duplicate names for the account" do
    GroupLabel.create!(name: "Priority")

    duplicate = GroupLabel.new(name: "priority")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end
end
