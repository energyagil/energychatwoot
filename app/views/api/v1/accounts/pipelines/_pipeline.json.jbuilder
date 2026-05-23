json.id pipeline.id
json.name pipeline.name
json.description pipeline.description
json.created_at pipeline.created_at
json.updated_at pipeline.updated_at

json.stages pipeline.pipeline_stages.order(:position) do |stage|
  json.id stage.id
  json.name stage.name
  json.position stage.position
  json.opportunities_count stage.pipeline_opportunities.count
  json.total_value stage.pipeline_opportunities.sum(:value).to_f
end
