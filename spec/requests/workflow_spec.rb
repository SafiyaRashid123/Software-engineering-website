require 'rails_helper'

RSpec.describe 'Feedback workflow', type: :request do
  let!(:classroom) { Classroom.create!(name: 'Class') }
  let!(:teacher) { User.create!(name: 'Teacher', email: 'teacher@example.com', password: 'password123') }
  let!(:alice) { User.create!(name: 'Alice', email: 'alice@example.com', password: 'password123') }
  let!(:bob) { User.create!(name: 'Bob', email: 'bob@example.com', password: 'password123') }
  let!(:round) { classroom.rounds.create!(title: 'Ideas', instructions: 'Share', deadline: 1.day.from_now) }
  let(:alice_work) { round.submissions.create!(user: alice, content: 'Alice work') }
  let(:bob_work) { round.submissions.create!(user: bob, content: 'Bob work') }

  before do
    Membership.create!(classroom: classroom, user: teacher, role: 'instructor')
    Membership.create!(classroom: classroom, user: alice, role: 'student')
    Membership.create!(classroom: classroom, user: bob, role: 'student')
    alice_work
    bob_work
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: 'password123' }
  end

  it 'assigns each student a different peer and prevents a repeat assignment' do
    sign_in(teacher)
    post assign_classroom_round_path(classroom, round)
    expect(Assignment.count).to eq(2)
    expect(alice_work.assignments.first.reviewer).to eq(bob)
    expect(bob_work.assignments.first.reviewer).to eq(alice)
    post assign_classroom_round_path(classroom, round)
    expect(Assignment.count).to eq(2)
  end

  it 'rejects assignments when there are too few submissions' do
    bob_work.destroy!
    sign_in(teacher)
    post assign_classroom_round_path(classroom, round)
    expect(Assignment.count).to eq(0)
  end

  it 'allows only the assigned reviewer to view and write feedback' do
    assignment = Assignment.create!(submission: alice_work, reviewer: bob)
    sign_in(alice)
    get assignment_path(assignment)
    expect(response).to have_http_status(:not_found)
    patch assignment_path(assignment), params: { feedback: 'Intrusion' }
    expect(response).to have_http_status(:not_found)
    delete logout_path
    sign_in(bob)
    patch assignment_path(assignment), params: { feedback: 'Clear idea.' }
    expect(assignment.reload.feedback).to eq('Clear idea.')
  end

  it 'rejects feedback after the deadline' do
    assignment = Assignment.create!(submission: alice_work, reviewer: bob)
    round.update!(deadline: 1.minute.ago)
    sign_in(bob)
    patch assignment_path(assignment), params: { feedback: 'Too late' }
    expect(assignment.reload.feedback).to be_nil
  end

  it 'hides feedback until the instructor releases it' do
    Assignment.create!(submission: alice_work, reviewer: bob, feedback: 'Useful suggestion')
    sign_in(alice)
    get classroom_round_path(classroom, round)
    expect(response.body).not_to include('Useful suggestion')
    delete logout_path
    sign_in(teacher)
    post release_classroom_round_path(classroom, round)
    delete logout_path
    sign_in(alice)
    get classroom_round_path(classroom, round)
    expect(response.body).to include('Useful suggestion')
  end

  it 'does not allow a student to release results' do
    sign_in(alice)
    post release_classroom_round_path(classroom, round)
    expect(response).to have_http_status(:forbidden)
    expect(round.reload.results_open).to be(false)
  end
end
