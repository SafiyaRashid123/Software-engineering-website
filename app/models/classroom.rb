class Classroom < ApplicationRecord
  has_many :memberships, dependent: :destroy
  has_many :users, through: :memberships
  has_many :rounds, dependent: :destroy
  validates :name, presence: true
end
