class AddNextActionToPipelineOpportunities < ActiveRecord::Migration[7.1]
  def change
    add_column :pipeline_opportunities, :next_action, :string
    add_column :pipeline_opportunities, :next_action_date, :date
    add_index :pipeline_opportunities, :next_action_date
  end
end
