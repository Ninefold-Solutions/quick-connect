class UpdateBucket < ApplicationService
  def initialize(batch, bucket, actor, notify = true)
    @batch = batch
    @bucket = bucket
    @actor = actor
    @notify = notify
  end

  def call
    update_bucket
    # add_event

    batch
  end

  private

  def update_bucket
    @batch.update(bucket: @bucket)
  end

  def add_event
    Event.new(eventable: @batch, action: 'update_bucket', action_for_context: @batch.bucket.humanize,
              trackable: @batch, user: @actor).save
  end

  attr_reader :batch, :bucket, :actor, :notify
end
