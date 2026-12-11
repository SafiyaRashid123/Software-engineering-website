class Round < ApplicationRecord
  belongs_to :classroom
  has_many :submissions, dependent: :destroy
  validates :title, :instructions, :deadline, presence: true

  def closed?
    # The deadline itself is closed; all comparisons use the application clock.
    deadline <= Time.current
  end
end
