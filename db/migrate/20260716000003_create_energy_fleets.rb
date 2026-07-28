class CreateEnergyFleets < ActiveRecord::Migration[7.1]
  def change
    create_table :energy_fleets do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :tipo, null: false, default: 0
      t.string :lider_nombre
      t.string :lider_telefono
      t.string :lider_email
      t.integer :estatus, null: false, default: 0

      t.timestamps
    end

    # Miembros/unidades de la flotilla (contactos de la cuenta B2C)
    add_reference :contacts, :fleet, null: true, index: true,
                                     foreign_key: { to_table: :energy_fleets }

    # Reuso del modelo financiero/ledger para flotillas ademas de empresas
    add_reference :energy_client_financials, :fleet, null: true,
                                                     index: { unique: true },
                                                     foreign_key: { to_table: :energy_fleets }
    change_column_null :energy_client_financials, :company_id, true

    add_reference :energy_client_movements, :fleet, null: true, index: true,
                                                    foreign_key: { to_table: :energy_fleets }
    change_column_null :energy_client_movements, :company_id, true
  end
end
