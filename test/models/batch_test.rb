require "test_helper"
require "tempfile"

class BatchTest < ActiveSupport::TestCase
  setup do
    @user = users(:regular)
    @account = @user.account
    ActsAsTenant.current_tenant = @account
  end

  test "sample contains batch import headers" do
    assert_equal %w[Account City State Website Linkedin Size], CSV.parse(Batch.sample, headers: true).headers
  end

  test "import builds batches for the current account" do
    Tempfile.create(["batches", ".csv"]) do |file|
      file.write("Account,City,State,Website,Linkedin,Size\nReading,Boston,MA,https://example.com,,10\n")
      file.rewind

      batches = Batch.import(file, @user)

      assert_equal ["Reading"], batches.map(&:name)
      assert_equal ["https://example.com"], batches.map(&:website)
      assert_equal [@account], batches.map(&:account)
      assert_equal ["bucket_1"], batches.map(&:bucket)
    end
  end

  test "import skips names already used by the account" do
    Batch.create!(name: "Reading")

    Tempfile.create(["batches", ".csv"]) do |file|
      file.write("Account,City,State,Website,Linkedin,Size\nreading,,,,,\nWriting,,,,,\n")
      file.rewind

      batches = Batch.import(file, @user)

      assert_equal ["Writing"], batches.map(&:name)
    end
  end

  test "save_all saves valid batches and counts them" do
    batches = [
      Batch.new(name: "Imported One"),
      Batch.new(name: "Imported One")
    ]

    assert_equal 1, Batch.save_all(batches)
    assert_equal 1, Batch.where(name: "Imported One").count
  end

  test "archived_at uses the latest bucket update event" do
    batch = Batch.create!(name: "Reading")
    Event.create!(user: @user, eventable: batch, trackable: batch, action: "update_bucket",
                  action_for_context: "Archive", account: @account)

    assert_equal Event.where(eventable: batch, action: "update_bucket").last.created_at,
                 batch.archived_at
  end

  test "archived_by_date puts the latest archived batch first" do
    older = Batch.create!(name: "Older")
    newer = Batch.create!(name: "Newer")
    Event.create!(user: @user, eventable: older, trackable: older, action: "update_bucket",
                  action_for_context: "Archive", account: @account, created_at: 2.days.ago)
    Event.create!(user: @user, eventable: newer, trackable: newer, action: "update_bucket",
                  action_for_context: "Archive", account: @account, created_at: 1.day.ago)

    names = Batch.archived_by_date(@account.id).where(name: ["Newer", "Older"]).pluck(:name)
    assert_equal ["Newer", "Older"], names
  end
end
