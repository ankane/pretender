ActiveRecord::Schema.define do
  create_table :users do |t|
    t.string :name
  end

  create_table :accounts, primary_key: [:city_id, :name] do |t|
    t.bigint :city_id
    t.string :name
  end
end
