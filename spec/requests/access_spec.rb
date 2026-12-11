require 'rails_helper'

RSpec.describe 'Class access', type: :request do
  let!(:classroom) { Classroom.create!(name: 'Private class') }
  let!(:student) { User.create!(name: 'Student', email: 'student@example.com', password: 'password123') }
  let!(:outsider) { User.create!(name: 'Outsider', email: 'outsider@example.com', password: 'password123') }
  let!(:round) { classroom.rounds.create!(title: 'Round', instructions: 'Share', deadline: 1.day.from_now) }
  before { Membership.create!(classroom: classroom, user: student, role: 'student') }

  it 'redirects unauthenticated visitors to sign in' do
    get classroom_path(classroom)
    expect(response).to redirect_to(login_path)
  end

  it 'does not expose another class through a direct URL' do
    post login_path, params: { email: outsider.email, password: 'password123' }
    get classroom_path(classroom)
    expect(response).to have_http_status(:not_found)
  end

  it 'prevents a student from creating a round by direct request' do
    post login_path, params: { email: student.email, password: 'password123' }
    post classroom_rounds_path(classroom), params: { round: { title: 'Unauthorised', instructions: 'Test', deadline: 2.days.from_now } }
    expect(response).to have_http_status(:forbidden)
    expect(classroom.rounds.count).to eq(1)
  end

  it 'rejects late submissions' do
    round.update!(deadline: 1.minute.ago)
    post login_path, params: { email: student.email, password: 'password123' }
    post submit_classroom_round_path(classroom, round), params: { content: 'Late work' }
    expect(round.submissions).to be_empty
  end

  it 'rejects incorrect credentials without creating a session' do
    post login_path, params: { email: student.email, password: 'wrong-password' }
    expect(response).to have_http_status(:unprocessable_entity)
    get classroom_path(classroom)
    expect(response).to redirect_to(login_path)
  end

  it 'filters rounds by title within the current class' do
    classroom.rounds.create!(title: 'Design critique', instructions: 'Review', deadline: 1.day.from_now)
    post login_path, params: { email: student.email, password: 'password123' }
    get classroom_path(classroom), params: { q: 'Design' }
    expect(response.body).to include('Design critique')
    expect(response.body).not_to include('Round</h3>')
  end
end
