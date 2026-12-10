class Round < ApplicationRecord
  belongs_to :classroom
  has_many :submissions, dependent: :destroy
  validates :title, :instructions, :deadline, presence: true

  def closed?
    deadline <= Time.current
  end
end
