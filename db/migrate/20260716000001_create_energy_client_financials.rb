class CreateEnergyClientFinancials < ActiveRecord::Migration[7.1]
  def change
    create_table :energy_client_financials do |t|
      t.references :account, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true, index: { unique: true }
      t.integer :modalidad, null: false, default: 0
      t.date :fecha_alta
      t.string :moneda, null: false, default: 'MXN'
      t.decimal :saldo_inicial, precision: 15, scale: 2, default: '0.0'
      t.decimal :linea_credito, precision: 15, scale: 2, default: '0.0'
      t.decimal :saldo_disponible, precision: 15, scale: 2, default: '0.0'
      t.decimal :saldo_pendiente, precision: 15, scale: 2, default: '0.0'
      t.decimal :consumo_mes_litros, precision: 15, scale: 3, default: '0.0'
      t.decimal :consumo_mes_importe, precision: 15, scale: 2, default: '0.0'
      t.date :proximo_vencimiento
      t.integer :dias_vencido, null: false, default: 0
      t.integer :semaforo
      t.integer :health_score
      t.jsonb :health_factors, null: false, default: {}
      t.datetime :sincronizado_en

      t.timestamps
    end

    add_index :energy_client_financials, :semaforo
    add_index :energy_client_financials, :health_score
  end
end
