if Rails.env.production? && ENV['SEED_DEMO'] != 'true'
  abort 'Set SEED_DEMO=true to create demonstration accounts.'
end

demo_ideas = {
  'alex' => 'I want to build a shared study planner that helps classmates divide tasks and track deadlines.',
  'sam' => 'My idea is a feedback board where project teams can collect suggestions and discuss improvements.',
  'jordan' => 'I would like to create a tool that helps students find suitable times for group meetings.'
}

demo_names = {
  'Alex' => 'Satoru Gojo',
  'Sam' => 'Nobita Nobi',
  'Jordan' => 'Tanjiro Kamado'
}

[['CSCI 3100 · Software Engineering', 'alpha'], ['UGEB 2301 · Design Thinking', 'beta']].each do |name, prefix|
  classroom = Classroom.find_or_create_by!(name: name)
  [['Instructor', 'instructor'], ['Alex', 'student'], ['Sam', 'student'], ['Jordan', 'student']].each do |person, role|
    user = User.find_or_initialize_by(email: "#{person.downcase}.#{prefix}@example.com")
    user.update!(name: demo_names.fetch(person, "#{person} #{prefix.capitalize}"), password: 'DemoPass123!')
    Membership.find_or_create_by!(classroom: classroom, user: user) { |m| m.role = role }
  end
  round = classroom.rounds.find_or_create_by!(title: 'First ideas') do |r|
    r.instructions = 'Share a short idea for your project. Give your peers specific, constructive suggestions.'
    r.deadline = 30.days.from_now
  end
  classroom.memberships.where(role: 'student').includes(:user).each do |membership|
    demo_name = membership.user.email.split('.').first
    next unless membership.user.email == "#{demo_name}.#{prefix}@example.com" && demo_ideas.key?(demo_name)
    submission = round.submissions.find_or_initialize_by(user: membership.user)
    placeholder = 'My idea is to create a small tool that helps students collaborate more effectively.'
    if submission.new_record? || submission.content == placeholder
      submission.update!(content: demo_ideas.fetch(demo_name))
    end
  end
end
