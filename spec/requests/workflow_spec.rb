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

  it 'prevents releasing a round before reviewers are assigned' do
    sign_in(teacher)
    post release_classroom_round_path(classroom, round)
    expect(round.reload.results_open).to be(false)
    expect(flash[:alert]).to eq('Assign reviewers before releasing feedback.')
  end

  it 'lets the instructor reopen an accidentally released round with no assignments' do
    round.update!(results_open: true)
    sign_in(teacher)
    get classroom_round_path(classroom, round)
    expect(response.body).to include('Reopen for reviewer assignment')
    post reopen_classroom_round_path(classroom, round)
    expect(round.reload.results_open).to be(false)
    post assign_classroom_round_path(classroom, round)
    expect(Assignment.count).to eq(2)
  end

  it 'does not reopen a round that already has an assignment and feedback' do
    assignment = Assignment.create!(submission: alice_work, reviewer: bob, feedback: 'Useful')
    round.update!(results_open: true)
    sign_in(teacher)
    post reopen_classroom_round_path(classroom, round)
    expect(round.reload.results_open).to be(true)
    expect(assignment.reload.feedback).to eq('Useful')
  end

  it 'prevents a student from reopening released results' do
    round.update!(results_open: true)
    sign_in(alice)
    post reopen_classroom_round_path(classroom, round)
    expect(response).to have_http_status(:forbidden)
    expect(round.reload.results_open).to be(true)
  end

  it 'lets an instructor create a valid round and rejects missing details' do
    sign_in(teacher)
    get new_classroom_round_path(classroom)
    expect(response).to have_http_status(:ok)
    post classroom_rounds_path(classroom), params: { round: { title: 'Peer review', instructions: 'Give advice', deadline: 2.days.from_now } }
    expect(classroom.rounds.exists?(title: 'Peer review')).to be(true)
    post classroom_rounds_path(classroom), params: { round: { title: '', instructions: '', deadline: '' } }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(classroom.rounds.count).to eq(2)
  end

  it 'rejects empty submissions without overwriting existing work' do
    sign_in(alice)
    post submit_classroom_round_path(classroom, round), params: { content: '  ' }
    expect(alice_work.reload.content).to eq('Alice work')
    expect(flash[:alert]).to include("Content can't be blank")
  end

  it 'prevents an instructor submitting work as a student' do
    sign_in(teacher)
    post submit_classroom_round_path(classroom, round), params: { content: 'Instructor work' }
    expect(response).to have_http_status(:forbidden)
    expect(round.submissions.where(user: teacher)).to be_empty
  end

  it 'rejects empty feedback without erasing an earlier review' do
    assignment = Assignment.create!(submission: alice_work, reviewer: bob, feedback: 'Useful feedback')
    sign_in(bob)
    patch assignment_path(assignment), params: { feedback: '  ' }
    expect(assignment.reload.feedback).to eq('Useful feedback')
    expect(flash[:alert]).to eq('Feedback cannot be empty.')
  end

  it 'denies an assigned reviewer who is no longer a class member' do
    assignment = Assignment.create!(submission: alice_work, reviewer: bob)
    bob.memberships.find_by!(classroom: classroom).destroy!
    sign_in(bob)
    get assignment_path(assignment)
    expect(response).to have_http_status(:forbidden)
    patch assignment_path(assignment), params: { feedback: 'Unauthorized' }
    expect(response).to have_http_status(:forbidden)
    expect(assignment.reload.feedback).to be_nil
  end

  it 'does not assign reviewers after the round closes' do
    round.update!(deadline: 1.minute.ago)
    sign_in(teacher)
    post assign_classroom_round_path(classroom, round)
    expect(Assignment.count).to eq(0)
    expect(flash[:alert]).to eq('Assignments are closed.')
  end

  it 'assigns a reviewer to a new submission without changing existing assignments' do
    carol = User.create!(name: 'Carol', email: 'carol@example.com', password: 'password123')
    Membership.create!(classroom: classroom, user: carol, role: 'student')
    sign_in(teacher)
    post assign_classroom_round_path(classroom, round)
    existing = Assignment.order(:id).pluck(:id, :submission_id, :reviewer_id)
    delete logout_path
    sign_in(carol)
    post submit_classroom_round_path(classroom, round), params: { content: 'Carol work' }
    submission = round.submissions.find_by!(user: carol)
    expect(submission.assignments.count).to eq(1)
    expect(submission.assignments.first.reviewer).not_to eq(carol)
    expect(Assignment.where(id: existing.map(&:first)).order(:id).pluck(:id, :submission_id, :reviewer_id)).to eq(existing)
    post submit_classroom_round_path(classroom, round), params: { content: 'Updated work' }
    expect(submission.assignments.count).to eq(1)
  end

  it 'does not leave an unassigned submission when no eligible reviewer remains' do
    carol = User.create!(name: 'Carol', email: 'carol2@example.com', password: 'password123')
    Membership.create!(classroom: classroom, user: carol, role: 'student')
    Assignment.create!(submission: alice_work, reviewer: bob)
    alice.memberships.find_by!(classroom: classroom).destroy!
    bob.memberships.find_by!(classroom: classroom).destroy!
    sign_in(carol)
    post submit_classroom_round_path(classroom, round), params: { content: 'Carol work' }
    expect(round.submissions.where(user: carol)).to be_empty
    expect(flash[:alert]).to include('No eligible reviewer')
  end

  it 'rejects submissions after results are released' do
    round.update!(results_open: true)
    sign_in(alice)
    post submit_classroom_round_path(classroom, round), params: { content: 'Changed after release' }
    expect(alice_work.reload.content).to eq('Alice work')
    expect(flash[:alert]).to include('results have been released')
  end
end
