PASSWORD = "Password123".freeze
rng = Random.new(2026)

def user!(klass, email, name, surname)
  klass.find_or_create_by!(email: email) do |u|
    u.name = name
    u.surname = surname
    u.password = PASSWORD
  end
end

lead = user!(Instructor, "elena.marku@gradebook.test", "Elena", "Marku")
second = user!(Instructor, "tomas.reyes@gradebook.test", "Tomas", "Reyes")

students = [
  %w[Arben Hoxha], %w[Lina Duka], %w[Noah Berger], %w[Sara Kelmendi],
  %w[Ilir Shehu], %w[Maya Lindqvist], %w[Dren Gashi], %w[Ana Popescu],
  %w[Luca Moretti], %w[Erza Bajrami], %w[Jonas Weber], %w[Klea Prifti]
].map do |name, surname|
  user!(Student, "#{name.downcase}.#{surname.downcase}@students.gradebook.test", name, surname)
end

SCHEMES = {
  exam_heavy: { "Quiz" => 0.10, "Midterm Exam" => 0.30, "Final Exam" => 0.60 },
  balanced: { "Lab Work" => 0.20, "Midterm Exam" => 0.25, "Team Project" => 0.25, "Final Exam" => 0.30 },
  project: { "Proposal" => 0.10, "Sprint Review 1" => 0.20, "Sprint Review 2" => 0.20, "Final Demo" => 0.50 }
}.freeze

COURSES = [
  [ "SE210", "Software Construction", "Fall 2024", :balanced, lead,
   "Principles of building maintainable software: version control, code review, refactoring, automated testing and continuous integration. Students work in pairs on an evolving codebase." ],
  [ "DB220", "Relational Database Design", "Fall 2024", :exam_heavy, lead,
   "Entity-relationship modelling, normalisation, SQL, indexing and transactions, with a focus on designing schemas for real applications." ],
  [ "NET310", "Computer Networks", "Spr 2025", :exam_heavy, second, nil ],
  [ "WEB330", "Server-Side Web Development", "Spr 2025", :balanced, lead,
   "Building data-driven web applications with an MVC framework: routing, persistence, authentication, REST APIs and deployment to the cloud." ],
  [ "HCI240", "Interaction Design", "Sum 2025", :project, lead, nil ],
  [ "SE210", "Software Construction", "Fall 2025", :balanced, lead,
   "Principles of building maintainable software: version control, code review, refactoring, automated testing and continuous integration. Students work in pairs on an evolving codebase." ],
  [ "ALG305", "Algorithm Analysis", "Fall 2025", :exam_heavy, second,
   "Asymptotic analysis, divide and conquer, greedy methods, dynamic programming and graph algorithms, with proofs of correctness." ],
  [ "SEC350", "Applied Security", "Fall 2025", :balanced, lead, nil ],
  [ "WEB330", "Server-Side Web Development", "Spr 2026", :balanced, lead,
   "Building data-driven web applications with an MVC framework: routing, persistence, authentication, REST APIs and deployment to the cloud." ],
  [ "ML360", "Intro to Machine Learning", "Spr 2026", :exam_heavy, lead,
   "Supervised and unsupervised learning, model evaluation, regularisation and practical work with real datasets." ],
  [ "CAP490", "Capstone Studio", "Spr 2026", :project, lead, nil ],
  [ "DB220", "Relational Database Design", "Fall 2026", :exam_heavy, lead,
   "Entity-relationship modelling, normalisation, SQL, indexing and transactions, with a focus on designing schemas for real applications." ],
  [ "CLD410", "Cloud Platforms", "Fall 2026", :balanced, lead, nil ],
  [ "MOB320", "Mobile App Development", "Fall 2026", :project, second, nil ]
].freeze

COURSES.each do |code, name, semester, scheme, instructor, catalog|
  course = Course.find_or_create_by!(code: code, semester: semester) do |c|
    c.name = name
    c.instructor = instructor
    c.catalog_data = catalog
  end

  SCHEMES.fetch(scheme).each do |title, weight|
    course.assessment_items.find_or_create_by!(title: title) { |a| a.weight = weight }
  end

  next if course.enrollments.exists?

  roster = students.shuffle(random: rng).first(rng.rand(6..9))
  roster.each { |s| course.enrollments.find_or_create_by!(student: s) }

  items = course.assessment_items.to_a
  items = items.first(items.size / 2) if semester == "Fall 2026"

  course.enrollments.each do |enrollment|
    ability = rng.rand(55..95)
    items.each do |item|
      enrollment.grades.find_or_create_by!(assessment_item: item) do |g|
        g.score = (ability + rng.rand(-15..15)).clamp(0, 120)
      end
    end
  end
end

puts "Seeded #{Instructor.count} instructors, #{Student.count} students, " \
     "#{Course.count} courses, #{AssessmentItem.count} assessment items, " \
     "#{Enrollment.count} enrollments, #{Grade.count} grades."
puts "Log in with any seeded email and the password #{PASSWORD}, e.g. #{lead.email}"
