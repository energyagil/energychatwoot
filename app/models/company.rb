# == Schema Information
#
# Table name: companies
#
#  id             :bigint           not null, primary key
#  contacts_count :integer
#  description    :text
#  domain         :string
#  name           :string           not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#  account_id     :bigint           not null
#
# Indexes
#
#  index_companies_on_account_and_domain   (account_id,domain) UNIQUE WHERE (domain IS NOT NULL)
#  index_companies_on_account_id           (account_id)
#  index_companies_on_name_and_account_id  (name,account_id)
#
class Company < ApplicationRecord
  include Avatarable
  validates :account_id, presence: true
  validates :name, presence: true, length: { maximum: 255 }
  validates :domain, allow_blank: true, uniqueness: { scope: :account_id }
  validates :description, length: { maximum: 1000 }

  belongs_to :account
  has_many :contacts, dependent: :nullify
  has_many :pipeline_opportunities, dependent: :nullify
  has_one :financial, class_name: 'EnergyClientFinancial', dependent: :destroy
  has_many :movements, class_name: 'EnergyClientMovement', dependent: :destroy

  scope :ordered_by_name, -> { order(:name) }
  scope :search_by_name_or_domain, lambda { |query|
    where('name ILIKE :search OR domain ILIKE :search', search: "%#{query.strip}%")
  }

  scope :order_on_contacts_count, lambda { |direction|
    order(
      Arel::Nodes::SqlLiteral.new(
        sanitize_sql_for_order("\"companies\".\"contacts_count\" #{direction} NULLS LAST")
      )
    )
  }

  # Used as the notification primary_actor payload (see Notification#push_event_data).
  # `meta` must be present because the notifications UI reads primary_actor.meta.
  def push_event_data
    {
      id: id,
      name: name,
      account_id: account_id,
      type: 'company',
      meta: {}
    }
  end
end
