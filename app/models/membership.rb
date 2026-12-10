class Membership < ApplicationRecord
  belongs_to :user
  belongs_to :classroom
  validates :role, inclusion: { in: %w[instructor student] }
  validates :user_id, uniqueness: { scope: :classroom_id }
end
