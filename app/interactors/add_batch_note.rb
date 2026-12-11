class AddBatchNote < ApplicationService
  def initialize(params, actor, batch)
    @note = Note.new(params)
    @actor = actor
    @batch = batch
  end

  def call
    add_note
    add_event
    note
  rescue ActiveRecord::RecordInvalid
    note
  end

  private

  def add_note
    note.user_id = actor.id
    note.batch_id = batch.id
    note.save!
  end

  def add_event
    Event.create(
      user: actor,
      action: "noted",
      action_for_context: "added a note for",
      trackable: note,
      action_context: "added a note",
      eventable: batch
    )
  end

  attr_reader :note, :actor, :batch
end
