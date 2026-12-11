class AddBatchToNotes < ActiveRecord::Migration[8.1]
  def change
    unless column_exists?(:notes, :batch_id)
      add_reference :notes, :batch, null: true, foreign_key: true
    end
  end
end
