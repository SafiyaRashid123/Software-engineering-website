require 'rails_helper'

RSpec.describe Assignment, type: :model do
  let(:classroom) { Classroom.create!(name: 'Class A') }
  let(:author) { User.create!(name: 'Author', email: 'author@example.com', password: 'password123') }
  let(:reviewer) { User.create!(name: 'Reviewer', email: 'reviewer@example.com', password: 'password123') }
  let(:round) { classroom.rounds.create!(title: 'Round', instructions: 'Share', deadline: 1.day.from_now) }
  let(:submission) { round.submissions.create!(user: author, content: 'My work') }

  before do
    Membership.create!(classroom: classroom, user: author, role: 'student')
    Membership.create!(classroom: classroom, user: reviewer, role: 'student')
  end

  it 'rejects self-review' do
    expect(Assignment.new(submission: submission, reviewer: author)).not_to be_valid
  end

  it 'rejects duplicate assignments' do
    Assignment.create!(submission: submission, reviewer: reviewer)
    expect(Assignment.new(submission: submission, reviewer: reviewer)).not_to be_valid
  end

  it 'rejects reviewers outside the class' do
    outsider = User.create!(name: 'Outside', email: 'outside@example.com', password: 'password123')
    expect(Assignment.new(submission: submission, reviewer: outsider)).not_to be_valid
  end
end
