class CreatePipelineActivities < ActiveRecord::Migration[7.1]
  def change
    create_table :pipeline_activities do |t|
      t.references :account, null: false, foreign_key: true
      t.references :pipeline_opportunity, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :activity_type, null: false
      t.text :note

      t.timestamps
    end
    add_index :pipeline_activities, :activity_type
  end
end
