class Organization < ApplicationRecord
  has_many :productions
  has_many :memberships
  has_many :equipment_items

  validates :name, presence: true
end
