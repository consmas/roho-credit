class Institution < ApplicationRecord
  has_many :financing_applications

  scope :active, -> { where(active: true) }

  validates :name, presence: true
end
