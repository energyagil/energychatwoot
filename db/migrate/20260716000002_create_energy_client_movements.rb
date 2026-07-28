class CreateEnergyClientMovements < ActiveRecord::Migration[7.1]
  def change
    create_table :energy_client_movements do |t|
      t.references :account, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.datetime :fecha, null: false
      t.integer :tipo, null: false, default: 0
      t.string :concepto
      t.decimal :monto, precision: 15, scale: 2, null: false, default: '0.0'
      t.decimal :saldo_resultante, precision: 15, scale: 2
      t.string :referencia
      t.integer :estatus, null: false, default: 0
      t.string :external_id

      t.timestamps
    end

    add_index :energy_client_movements, [:company_id, :fecha]
    add_index :energy_client_movements, :external_id
  end
end
