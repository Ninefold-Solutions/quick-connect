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
      assert_equal ["archive"], batches.map(&:bucket)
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
end
