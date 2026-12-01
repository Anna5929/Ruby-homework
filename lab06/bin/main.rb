require_relative '../lib/grade_storage'
require_relative '../lib/student_performance_app'

csv_path = File.expand_path('../data/students.csv', __dir__)
report_path = File.expand_path('../report.txt', __dir__)

storage = GradeStorage.new(csv_path)
app = StudentPerformanceApp.new(storage, report_path)

app.run