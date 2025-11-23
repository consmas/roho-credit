class CreateCoreEntities < ActiveRecord::Migration[8.0]
  def change
    create_table :merchants do |t|
      t.string :name, null: false
      t.string :api_key, null: false
      t.string :webhook_signing_secret, null: false
      t.string :webhook_url
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :merchants, :api_key, unique: true

    create_table :institutions do |t|
      t.string :name, null: false
      t.string :contact_email
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    create_table :financing_applications do |t|
      t.references :merchant, null: false, foreign_key: true
      t.references :institution, null: false, foreign_key: true
      t.string :status, null: false, default: "pending"
      t.string :external_order_id, null: false
      t.integer :amount_cents, null: false
      t.string :currency, null: false, default: "GHS"
      t.string :customer_first_name, null: false
      t.string :customer_last_name, null: false
      t.string :customer_email, null: false
      t.string :customer_phone, null: false
      t.date :customer_date_of_birth
      t.string :customer_address
      t.string :customer_city
      t.string :customer_country
      t.string :id_number
      t.string :employment_status
      t.string :employer_name
      t.integer :monthly_income_cents
      t.boolean :consent_given, null: false, default: false
      t.datetime :consented_at
      t.string :request_ip
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :financing_applications, %i[merchant_id external_order_id]

    create_table :audit_logs do |t|
      t.references :merchant, foreign_key: true
      t.string :record_type
      t.bigint :record_id
      t.string :event_type, null: false
      t.jsonb :data, null: false, default: {}

      t.timestamps
    end

    add_index :audit_logs, %i[record_type record_id]
  end
end
