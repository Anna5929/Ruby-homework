class Grade
  attr_reader :name, :subject, :grade

  def initialize(name:, subject:, grade:)
    @name = validate_text(name, 'Ім’я студента').freeze
    @subject = validate_text(subject, 'Назва предмета').freeze
    @grade = validate_grade(grade)
  end

  def update_grade(new_grade)
    @grade = validate_grade(new_grade)
  end

  def to_a
    [name, subject, grade]
  end

  private

  def validate_text(value, field_name)
    unless value.is_a?(String) && !value.strip.empty?
      raise ArgumentError, "#{field_name} не може бути порожнім."
    end

    value.strip
  end

  def validate_grade(value)
    number = case value
             when Integer
               value
             when String
               Integer(value.strip, 10)
             else
               raise ArgumentError
             end

    unless number.between?(0, 100)
      raise ArgumentError
    end

    number
  rescue ArgumentError
    raise ArgumentError, 'Оцінка повинна бути цілим числом від 0 до 100.'
  end
end