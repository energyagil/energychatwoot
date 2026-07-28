json.id company.id
json.name company.name
json.contacts_count company.contacts_count
json.domain company.domain
json.description company.description
json.avatar_url company.avatar_url
json.created_at company.created_at
json.updated_at company.updated_at

if company.financial.present?
  json.financial do
    json.modalidad company.financial.modalidad
    json.semaforo company.financial.semaforo
    json.health_score company.financial.health_score
    json.saldo_disponible company.financial.saldo_disponible
    json.saldo_pendiente company.financial.saldo_pendiente
  end
end
