class Submission < ApplicationRecord
  belongs_to :round
  belongs_to :user
  has_many :assignments, dependent: :destroy
  validates :content, presence: true
  validates :user_id, uniqueness: { scope: :round_id }
  validate :student_in_class

  private

  def student_in_class
    # A user can submit only as a student in the round's class.
    return if round && round.classroom.memberships.exists?(user_id: user_id, role: 'student')
    errors.add(:user, 'must be a student in this class')
  end
end
