# Rows come out in a fixed order (by topic ID, then by the file's, tag's or author's ID), so the same
# data always gives the same file. Without an ORDER BY, PostgreSQL returns rows in whatever order it
# finds them, which changes after updates.
class CsvGenerator::Base
  def perform
    CSV.generate(row_sep: "\n") do |csv|
      csv << headers
      scope.each do |row|
        csv << row
      end
    end
  end
end
