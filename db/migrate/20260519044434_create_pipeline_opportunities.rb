class CreatePipelineOpportunities < ActiveRecord::Migration[7.1]
  def change
    create_table :pipeline_opportunities do |t|
      t.references :account, null: false, foreign_key: true
      t.references :pipeline, null: false, foreign_key: true
      t.references :pipeline_stage, null: false, foreign_key: true
      t.references :contact, foreign_key: true
      t.references :company, foreign_key: true
      t.references :assignee, foreign_key: { to_table: :users }
      t.string :name, null: false
      t.decimal :value, precision: 15, scale: 2, default: 0.0
      t.integer :position, null: false, default: 0
      t.jsonb :custom_attributes, default: {}

      t.timestamps
    end
    add_index :pipeline_opportunities, [:pipeline_stage_id, :position]
  end
end
