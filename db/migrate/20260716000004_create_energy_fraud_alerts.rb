class CreateEnergyFraudAlerts < ActiveRecord::Migration[7.1]
  def change
    create_table :energy_fraud_alerts do |t|
      t.references :account, null: false, foreign_key: true
      t.references :contact, null: false, foreign_key: true
      t.integer :tipo, null: false, default: 0
      t.integer :severidad, null: false, default: 0
      t.integer :score, null: false, default: 0
      t.jsonb :detalle, null: false, default: {}
      t.integer :estatus, null: false, default: 0
      t.datetime :detectado_en

      t.timestamps
    end

    add_index :energy_fraud_alerts, [:contact_id, :tipo], unique: true
    add_index :energy_fraud_alerts, [:account_id, :estatus]
    add_index :energy_fraud_alerts, :severidad
  end
end
