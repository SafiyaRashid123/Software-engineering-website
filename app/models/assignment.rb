class Assignment < ApplicationRecord
  belongs_to :submission
  belongs_to :reviewer, class_name: 'User'
  validates :reviewer_id, uniqueness: { scope: :submission_id }
  validate :eligible_reviewer

  private

  def eligible_reviewer
    return unless submission
    # Reviewer eligibility is checked against the submission's class, not a global role.
    errors.add(:reviewer, 'cannot review their own work') if reviewer_id == submission.user_id
    unless submission.round.classroom.memberships.exists?(user_id: reviewer_id, role: 'student')
      errors.add(:reviewer, 'must be a student in this class')
    end
  end
end
