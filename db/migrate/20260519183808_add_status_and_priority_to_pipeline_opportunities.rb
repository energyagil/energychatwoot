class AddStatusAndPriorityToPipelineOpportunities < ActiveRecord::Migration[7.1]
  def change
    add_column :pipeline_opportunities, :status, :integer, default: 1, null: false
    add_column :pipeline_opportunities, :priority, :integer, default: 1, null: false
    add_index :pipeline_opportunities, :status
    add_index :pipeline_opportunities, :priority
  end
end
