json.id opportunity.id
json.name opportunity.name
json.value opportunity.value.to_f
json.position opportunity.position
json.pipeline_id opportunity.pipeline_id
json.pipeline_stage_id opportunity.pipeline_stage_id
json.status opportunity.status
json.priority opportunity.priority
json.next_action opportunity.next_action
json.next_action_date opportunity.next_action_date
json.custom_attributes opportunity.custom_attributes
json.created_at opportunity.created_at
json.updated_at opportunity.updated_at
json.notes_count opportunity.pipeline_notes.count
json.activity_counts opportunity.pipeline_activities.group(:activity_type).count

if opportunity.contact
  json.contact do
    json.id opportunity.contact.id
    json.name opportunity.contact.name
    json.thumbnail opportunity.contact.avatar_url
  end
end

if opportunity.company
  json.company do
    json.id opportunity.company.id
    json.name opportunity.company.name
  end
end

if opportunity.assignee
  json.assignee do
    json.id opportunity.assignee.id
    json.name opportunity.assignee.name
    json.thumbnail opportunity.assignee.avatar_url
  end
end
