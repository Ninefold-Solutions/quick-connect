class CreateGroupLabels < ActiveRecord::Migration[8.1]
  def change
    create_table :group_labels do |t|
      t.references :account, null: false
      t.string :name
      t.string :color, default: "gray", null: false

      t.timestamps
    end

    create_join_table :batches, :group_labels
  end
end
