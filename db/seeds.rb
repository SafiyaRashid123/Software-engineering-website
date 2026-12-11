if Rails.env.production? && ENV['SEED_DEMO'] != 'true'
  abort 'Set SEED_DEMO=true to create demonstration accounts.'
end

classes = [
  {
    name: 'CSCI 3100 · Software Engineering',
    instructor: ['Jake Peralta', 'jake.peralta@example.com', ['instructor.alpha@example.com']],
    students: [
      ['Satoru Gojo', 'satoru.gojo@example.com', ['alex.alpha@example.com', 'satoru.alpha@example.com'], 'I want to build a shared study planner that helps classmates divide tasks and track deadlines.'],
      ['Nobita Nobi', 'nobita.nobi@example.com', ['sam.alpha@example.com', 'nobita.alpha@example.com'], 'My idea is a feedback board where project teams can collect suggestions and discuss improvements.'],
      ['Tanjiro Kamado', 'tanjiro.kamado@example.com', ['jordan.alpha@example.com', 'tanjiro.alpha@example.com'], 'I would like to create a tool that helps students find suitable times for group meetings.']
    ]
  },
  {
    name: 'UGEB 2301 · Design Thinking',
    instructor: ['Amy Santiago', 'amy.santiago@example.com', ['instructor.beta@example.com']],
    students: [
      ['Natasha Romanoff', 'natasha.romanoff@example.com', ['alex.beta@example.com', 'satoru.beta@example.com', 'satoru.gojo.class2@example.com'], 'I want to design a campus navigation tool with accessible routes and clear directions.'],
      ['Melinda May', 'melinda.may@example.com', ['sam.beta@example.com', 'nobita.beta@example.com', 'nobita.nobi.class2@example.com'], 'My idea is a simple way for classmates to share and discover study resources.'],
      ['Daisy Johnson', 'daisy.johnson@example.com', ['jordan.beta@example.com', 'tanjiro.beta@example.com', 'tanjiro.kamado.class2@example.com'], 'I would like to explore an app that helps teams gather and organise project ideas.']
    ]
  }
]

ActiveRecord::Base.transaction do
  classes.each do |demo_class|
    classroom = Classroom.find_or_create_by!(name: demo_class[:name])
    accounts = [[*demo_class[:instructor], 'instructor']] + demo_class[:students].map do |name, email, old_emails, _idea|
      [name, email, old_emails, 'student']
    end

    accounts.each do |name, email, old_emails, role|
      matches = User.where(email: [email, *old_emails]).to_a
      raise "Conflicting demo accounts for #{email}" if matches.size > 1

      # Keep submissions and assignments linked to the same account when a demo login changes.
      user = matches.first || User.new
      user.update!(email: email, name: name, password: 'DemoPass123!')
      Membership.find_or_create_by!(classroom: classroom, user: user) { |membership| membership.role = role }
    end

    round = classroom.rounds.find_or_create_by!(title: 'First ideas') do |r|
      r.instructions = 'Share a short idea for your project. Give your peers specific, constructive suggestions.'
      r.deadline = 30.days.from_now
    end
    demo_class[:students].each do |_name, email, _old_emails, idea|
      user = User.find_by!(email: email)
      submission = round.submissions.find_or_initialize_by(user: user)
      placeholder = 'My idea is to create a small tool that helps students collaborate more effectively.'
      submission.update!(content: idea) if submission.new_record? || submission.content == placeholder
    end
  end
end
