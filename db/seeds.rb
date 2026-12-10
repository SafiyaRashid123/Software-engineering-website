if Rails.env.production? && ENV['SEED_DEMO'] != 'true'
  abort 'Set SEED_DEMO=true to create demonstration accounts.'
end

[['CSCI 3100 · Software Engineering', 'alpha'], ['UGEB 2301 · Design Thinking', 'beta']].each do |name, prefix|
  classroom = Classroom.find_or_create_by!(name: name)
  [['Instructor', 'instructor'], ['Alex', 'student'], ['Sam', 'student'], ['Jordan', 'student']].each do |person, role|
    user = User.find_or_initialize_by(email: "#{person.downcase}.#{prefix}@example.com")
    user.update!(name: "#{person} #{prefix.capitalize}", password: 'DemoPass123!')
    Membership.find_or_create_by!(classroom: classroom, user: user) { |m| m.role = role }
  end
  round = classroom.rounds.find_or_create_by!(title: 'First ideas') do |r|
    r.instructions = 'Share a short idea for your project. Give your peers specific, constructive suggestions.'
    r.deadline = 30.days.from_now
  end
  classroom.memberships.where(role: 'student').includes(:user).each do |membership|
    round.submissions.find_or_create_by!(user: membership.user) { |s| s.content = "My idea is to create a small tool that helps students collaborate more effectively." }
  end
end
