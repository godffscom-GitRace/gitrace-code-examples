# [714] 파일 입출력 - File I/O
# 레벨: 2 | Ruby로 파일을 읽고 쓰는 방법을 배웁니다

require "json"
require "tmpdir"
require "csv"

# 임시 디렉토리 사용
dir = Dir.mktmpdir

# ===== 파일 쓰기 =====
puts "=== 파일 쓰기 ==="
path = File.join(dir, "sample.txt")

# 기본 쓰기
File.write(path, "Hello, Ruby!\n안녕하세요\n세 번째 줄\n")
puts "파일 생성: #{path}"

# 추가 쓰기
File.open(path, "a") do |f|
  f.puts "추가된 줄"
  f.write "마지막 줄\n"
end

# ===== 파일 읽기 =====
puts "\n=== 파일 읽기 ==="
content = File.read(path)
puts content

lines = File.readlines(path, chomp: true)
puts "줄 수: #{lines.length}"
lines.each_with_index { |line, i| puts "#{i+1}: #{line}" }

# 줄 단위로 처리
File.foreach(path) { |line| print line.upcase }
puts

# ===== 파일 정보 =====
puts "\n=== 파일 정보 ==="
puts "존재: #{File.exist?(path)}"
puts "크기: #{File.size(path)} bytes"
puts "디렉토리?: #{File.directory?(path)}"
puts "파일?: #{File.file?(path)}"
puts "확장자: #{File.extname(path)}"
puts "파일명: #{File.basename(path)}"
puts "디렉토리: #{File.dirname(path)}"

# ===== JSON 파일 =====
puts "\n=== JSON ==="
json_path = File.join(dir, "data.json")
data = { users: [{ name: "철수", age: 25 }, { name: "영희", age: 30 }] }

File.write(json_path, JSON.pretty_generate(data))
loaded = JSON.parse(File.read(json_path), symbolize_names: true)
puts loaded[:users].map { |u| "#{u[:name]}(#{u[:age]})" }.inspect

# ===== CSV 파일 =====
puts "\n=== CSV ==="
csv_path = File.join(dir, "scores.csv")

CSV.open(csv_path, "w") do |csv|
  csv << ["이름", "점수", "등급"]
  [["철수", 88, "B"], ["영희", 95, "A"], ["민수", 72, "C"]].each { |row| csv << row }
end

CSV.foreach(csv_path, headers: true) do |row|
  puts "#{row["이름"]}: #{row["점수"]}점 (#{row["등급"]})"
end

# ===== 디렉토리 =====
puts "\n=== 디렉토리 ==="
sub_dir = File.join(dir, "sub")
Dir.mkdir(sub_dir)
puts "생성: #{sub_dir}"
puts "목록: #{Dir.entries(dir).reject { |f| f.start_with?(".") }.inspect}"

# 임시 디렉토리 정리
FileUtils.remove_entry(dir)
