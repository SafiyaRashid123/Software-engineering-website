class User < ApplicationRecord
  has_secure_password
  has_many :memberships, dependent: :destroy
  has_many :classrooms, through: :memberships
  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :name, :email, presence: true
  validates :email, uniqueness: true
end
