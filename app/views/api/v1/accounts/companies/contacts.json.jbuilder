json.meta do
  json.total_count @contacts_count
  json.page params[:page] || 1
end

json.payload do
  json.array! @contacts do |contact|
    json.id contact.id
    json.name contact.name
    json.email contact.email
    json.phone_number contact.phone_number
    json.thumbnail contact.avatar_url
    json.additional_attributes contact.additional_attributes
    json.company_id contact.company_id
    json.created_at contact.created_at
  end
end
