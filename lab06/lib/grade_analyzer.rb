class GradeAnalyzer
  def initialize(grades)
    @grades = grades
  end

  def students
    @grades.group_by(&:name)
  end

  def student_averages
    averages_by(:name)
  end

  def subject_averages
    averages_by(:subject)
  end

  def highest_students
    averages = student_averages
    maximum = averages.values.max

    averages.select { |_name, average| average == maximum }
  end

  def lowest_students
    averages = student_averages
    minimum = averages.values.min

    averages.select { |_name, average| average == minimum }
  end

  def find_student(name)
    @grades.select do |record|
      record.name.casecmp?(name.strip)
    end
  end

  def average(grades)
    return nil if grades.empty?

    grades.sum(&:grade).fdiv(grades.size)
  end

  def report
    return "Статистичний звіт\n\nДані про студентів відсутні.\n" if @grades.empty?

    lines = [
      'СТАТИСТИЧНИЙ ЗВІТ',
      "Кількість студентів: #{students.size}",
      "Кількість предметів: #{subject_averages.size}",
      "Кількість оцінок: #{@grades.size}",
      "Загальний середній бал: #{format('%.2f', average(@grades))}",
      '',
      'Список студентів та оцінок:'
    ]

    students.each do |name, records|
      lines << name

      records.each do |record|
        lines << "  #{record.subject}: #{record.grade}"
      end
    end

    sections = {
      'Середні бали студентів:' => student_averages,
      'Найвищий середній бал:' => highest_students,
      'Найнижчий середній бал:' => lowest_students,
      'Середні бали за предметами:' => subject_averages
    }

    sections.each do |title, values|
      lines << ''
      lines << title

      values.each do |name, value|
        lines << "#{name}: #{format('%.2f', value)}"
      end
    end

    lines.join("\n") + "\n"
  end

  private

  def averages_by(attribute)
    @grades.group_by(&attribute).transform_values do |records|
      average(records)
    end
  end
end