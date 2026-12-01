require 'csv'
require 'tempfile'
require_relative 'grade'

class GradeStorage
  HEADERS = %w[name subject grade].freeze

  class ReadError < StandardError; end
  class WriteError < StandardError; end
  class DataError < StandardError; end

  def initialize(path)
    @path = path
  end

  def load
    begin
      table = CSV.read(@path, headers: true, encoding: 'bom|utf-8')
    rescue Errno::ENOENT
      raise ReadError, 'CSV-файл не знайдено.'
    rescue CSV::MalformedCSVError => e
      raise DataError, "Некоректний формат CSV: #{e.message}"
    rescue SystemCallError, IOError => e
      raise ReadError, "Помилка читання файлу: #{e.message}"
    end

    return [] if table.headers.empty?

    unless table.headers == HEADERS
      raise DataError, 'CSV-файл повинен містити заголовки name,subject,grade.'
    end

    table.map.with_index(2) do |row, line_number|
      parse_row(row, line_number)
    end
  end

  def save(grades)
    begin
      Tempfile.create(['students', '.csv'], File.dirname(@path)) do |file|
        file.close

        CSV.open(file.path, 'w', encoding: 'UTF-8') do |csv|
          csv << HEADERS
          grades.each { |record| csv << record.to_a }
        end

        File.rename(file.path, @path)
      end
    rescue SystemCallError, IOError => e
      raise WriteError, "Помилка збереження файлу: #{e.message}"
    end
  end

  private

  def parse_row(row, line_number)
    unless row.fields.size == HEADERS.size
      raise DataError, "Запис #{line_number}: неправильна кількість полів."
    end

    Grade.new(
      name: row['name'],
      subject: row['subject'],
      grade: row['grade']
    )
  rescue ArgumentError => e
    raise DataError, "Запис #{line_number}: #{e.message}"
  end
end