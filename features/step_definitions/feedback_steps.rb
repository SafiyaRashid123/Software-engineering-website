Given('a student belongs to a class with an open round') do
  @classroom = Classroom.create!(name: 'Software Engineering')
  @student = User.create!(name: 'Alex', email: 'alex@example.com', password: 'password123')
  Membership.create!(classroom: @classroom, user: @student, role: 'student')
  @round = @classroom.rounds.create!(title: 'Ideas', instructions: 'Share an idea', deadline: 1.day.from_now)
end

When('the student signs in and submits their work') do
  visit login_path
  expect(page).to have_content('Course demonstration')
  expect(page).to have_content('Not an official CUHK service')
  fill_in 'Email address', with: @student.email
  fill_in 'Password', with: 'password123'
  click_button 'Sign in'
  click_link 'Software Engineering'
  click_link 'Ideas'
  fill_in 'Your work', with: 'A tool for classmates.'
  click_button 'Save submission'
end

Then('the submission is saved') do
  expect(page).to have_content('Work saved.')
  expect(@round.submissions.find_by!(user: @student).content).to eq('A tool for classmates.')
end

Then('unreleased feedback is hidden') do
  expect(page).to have_content('Your instructor hasn’t released feedback yet.')
end

Given('a class has an instructor and two submitted works') do
  @classroom = Classroom.create!(name: 'Software Engineering')
  @teacher = User.create!(name: 'Teacher', email: 'teacher@example.com', password: 'password123')
  @author = User.create!(name: 'Alice', email: 'alice@example.com', password: 'password123')
  @reviewer = User.create!(name: 'Bob', email: 'bob@example.com', password: 'password123')
  Membership.create!(classroom: @classroom, user: @teacher, role: 'instructor')
  [@author, @reviewer].each { |user| Membership.create!(classroom: @classroom, user: user, role: 'student') }
  @round = @classroom.rounds.create!(title: 'Ideas', instructions: 'Share an idea', deadline: 1.day.from_now)
  @round.submissions.create!(user: @author, content: 'Alice work')
  @round.submissions.create!(user: @reviewer, content: 'Bob work')
end

def sign_in_as(user)
  visit login_path
  fill_in 'Email address', with: user.email
  fill_in 'Password', with: 'password123'
  click_button 'Sign in'
end

When('the instructor assigns reviewers') do
  sign_in_as(@teacher)
  visit classroom_round_path(@classroom, @round)
  click_button 'Assign reviewers'
  click_button 'Sign out'
end

When('an assigned student submits feedback') do
  sign_in_as(@reviewer)
  visit classroom_round_path(@classroom, @round)
  click_link 'Alice’s work'
  fill_in 'Your feedback', with: 'A useful suggestion'
  click_button 'Save feedback'
  click_button 'Sign out'
end

When('the instructor releases the results') do
  sign_in_as(@teacher)
  visit classroom_round_path(@classroom, @round)
  click_button 'Release feedback'
  click_button 'Sign out'
end

Then('the author can read the feedback') do
  sign_in_as(@author)
  visit classroom_round_path(@classroom, @round)
  expect(page).to have_content('A useful suggestion')
end

Given('there is another private class') do
  @other_class = Classroom.create!(name: 'Other class')
end

When('the student signs in and visits the other class directly') do
  sign_in_as(@student)
  begin
    visit classroom_path(@other_class)
  rescue ActiveRecord::RecordNotFound
    @access_denied = true
  end
end

Then('access to the other class is denied') do
  expect(@access_denied || page.status_code == 404).to be_truthy
end

When('the instructor tries to release the results without assignments') do
  sign_in_as(@teacher)
  visit classroom_round_path(@classroom, @round)
  click_button 'Release feedback'
end

Then('the results remain hidden') do
  expect(page).to have_content('Assign reviewers before releasing feedback.')
  expect(@round.reload.results_open).to be(false)
end

Given('the round deadline has passed') do
  @round.update!(deadline: 1.minute.ago)
end

When('the student opens the closed round') do
  sign_in_as(@student)
  visit classroom_round_path(@classroom, @round)
end

Then('the student cannot submit work') do
  expect(page).to have_content('Closed')
  expect(page).not_to have_button('Save submission')
  expect(@round.submissions).to be_empty
end

Given("a review of Alice's work is assigned to Bob") do
  submission = @round.submissions.find_by!(user: @author)
  @review = Assignment.create!(submission: submission, reviewer: @reviewer)
end

When('Alice visits that review directly') do
  sign_in_as(@author)
  begin
    visit assignment_path(@review)
  rescue ActiveRecord::RecordNotFound
    @review_denied = true
  end
end

Then('access to the review is denied') do
  expect(@review_denied || page.status_code == 404).to be_truthy
end
