class Organization < ApplicationRecord
  has_many :productions
  has_many :memberships

  validates :name, presence: true
end
