class CreatePipelineNotes < ActiveRecord::Migration[7.1]
  def change
    create_table :pipeline_notes do |t|
      t.references :pipeline_opportunity, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false

      t.timestamps
    end
  end
end
