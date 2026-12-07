class Organization < ApplicationRecord
  has_many :productions

  validates :name, presence: true
end
