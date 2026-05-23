json.payload do
  json.array! @opportunities do |opportunity|
    json.partial! 'api/v1/accounts/pipeline_opportunities/opportunity', opportunity: opportunity
  end
end
