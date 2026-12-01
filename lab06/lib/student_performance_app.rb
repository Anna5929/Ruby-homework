require_relative 'grade'
require_relative 'grade_storage'
require_relative 'grade_analyzer'

class StudentPerformanceApp
  def initialize(storage, report_path)
    @storage = storage
    @report_path = report_path
    @grades = []
  end

  def run
    begin
      @grades = @storage.load
    rescue GradeStorage::ReadError, GradeStorage::DataError => e
      warn "Помилка: #{e.message}"
      return
    end

    puts 'Дані успішно завантажено.'
    puts 'Список оцінок порожній.' if @grades.empty?

    loop do
      show_menu

      print 'Оберіть дію: '
      input = gets
      break if input.nil?

      choice = input.strip
      break if choice == '0'

      begin
        handle_choice(choice)
      rescue ArgumentError, GradeStorage::WriteError => e
        warn "Помилка: #{e.message}"
      rescue EOFError
        break
      end
    end

    puts 'Роботу програми завершено.'
  end

  private

  def analyzer
    GradeAnalyzer.new(@grades)
  end

  def show_menu
    puts <<~MENU

      ========== АНАЛІЗ УСПІШНОСТІ СТУДЕНТІВ ==========

      1. Показати всіх студентів та їхні оцінки
      2. Середній бал кожного студента
      3. Найвищий та найнижчий середній бал
      4. Середній бал за кожним предметом
      5. Пошук студента за іменем
      6. Додати оцінку
      7. Редагувати оцінку
      8. Видалити оцінку
      9. Сформувати статистичний звіт
      0. Вихід

    MENU
  end

  def handle_choice(choice)
    case choice
    when '1' then show_students
    when '2' then show_student_averages
    when '3' then show_extremes
    when '4' then show_subject_averages
    when '5' then search_student
    when '6' then add_grade
    when '7' then edit_grade
    when '8' then delete_grade
    when '9' then save_report
    else
      puts 'Некоректний пункт меню. Спробуйте ще раз.'
    end
  end

  def show_students
    return puts 'Дані про студентів відсутні.' if @grades.empty?

    puts "\nСписок студентів та їхніх оцінок:"

    analyzer.students.each do |name, records|
      puts "\n#{name}:"

      records.each do |record|
        puts "  #{record.subject}: #{record.grade}"
      end
    end
  end

  def show_student_averages
    puts "\nСередні бали студентів:"
    print_averages(analyzer.student_averages)
  end

  def show_subject_averages
    puts "\nСередні бали за предметами:"
    print_averages(analyzer.subject_averages)
  end

  def show_extremes
    return puts 'Дані для аналізу відсутні.' if @grades.empty?

    puts "\nНайвищий середній бал:"
    print_averages(analyzer.highest_students)

    puts "\nНайнижчий середній бал:"
    print_averages(analyzer.lowest_students)
  end

  def print_averages(averages)
    return puts 'Дані відсутні.' if averages.empty?

    averages.each do |name, average|
      puts "#{name}: #{format('%.2f', average)}"
    end
  end

  def search_student
    name = prompt('Введіть ім’я студента: ')

    raise ArgumentError, 'Ім’я не може бути порожнім.' if name.empty?

    records = analyzer.find_student(name)

    return puts 'Студента не знайдено.' if records.empty?

    puts "\nРезультати пошуку:"

    records.each do |record|
      puts "#{record.name} | #{record.subject} | #{record.grade}"
    end

    puts "Середній бал: #{format('%.2f', analyzer.average(records))}"
  end

  def add_grade
    record = Grade.new(
      name: prompt('Ім’я студента: '),
      subject: prompt('Назва предмета: '),
      grade: prompt('Оцінка (0–100): ')
    )

    save_changes(@grades + [record])

    puts 'Оцінку успішно додано.'
  end

  def edit_grade
    index = select_grade_index
    return if index.nil?

    updated_record = @grades[index].dup

    new_grade = prompt('Введіть нову оцінку (0–100): ')
    updated_record.update_grade(new_grade)

    updated_grades = @grades.dup
    updated_grades[index] = updated_record

    save_changes(updated_grades)

    puts 'Оцінку успішно змінено.'
  end

  def delete_grade
    index = select_grade_index
    return if index.nil?

    confirmation = prompt('Видалити цю оцінку? (y/n): ')

    unless confirmation.casecmp?('y')
      return puts 'Видалення скасовано.'
    end

    updated_grades = @grades.dup
    updated_grades.delete_at(index)

    save_changes(updated_grades)

    puts 'Оцінку успішно видалено.'
  end

  def select_grade_index
    if @grades.empty?
      puts 'Список оцінок порожній.'
      return nil
    end

    puts "\nСписок оцінок:"

    @grades.each_with_index do |record, index|
      puts "#{index + 1}. #{record.name} | #{record.subject} | #{record.grade}"
    end

    puts '0. Скасувати'

    input = prompt('Оберіть номер запису: ')

    begin
      number = Integer(input, 10)
    rescue ArgumentError
      raise ArgumentError, 'Номер запису повинен бути цілим числом.'
    end

    return nil if number.zero?

    unless number.between?(1, @grades.size)
      raise ArgumentError, 'Запис із таким номером відсутній.'
    end

    number - 1
  end

  def save_changes(updated_grades)
    @storage.save(updated_grades)
    @grades = updated_grades
  end

  def save_report
    report = analyzer.report

    begin
      File.write(@report_path, report, encoding: 'UTF-8')
    rescue SystemCallError, IOError => e
      warn "Помилка запису звіту: #{e.message}"
      return
    end

    puts 'Статистичний звіт успішно сформовано.'
    puts "Файл: #{@report_path}"
  end

  def prompt(message)
    print message

    input = gets
    raise EOFError if input.nil?

    input.strip
  end
end