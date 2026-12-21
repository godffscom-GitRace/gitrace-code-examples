# [717] 정규표현식 고급 - Regex & String Advanced
# 레벨: 2 | 정규표현식과 고급 문자열 처리를 배웁니다

# ===== 정규표현식 기본 =====
email  = "user.name+tag@example.co.kr"
phone  = "010-1234-5678"
url    = "https://www.example.com/path?q=ruby"

# match?
puts email.match?(/\A[\w+\-.]+@[a-z\d\-.]+\.[a-z]+\z/i)
puts phone.match?(/\A\d{3}-\d{4}-\d{4}\z/)

# match: 캡처 그룹
if m = email.match(/\A([\w+\-.]+)@([a-z\d\-.]+)\.([a-z]+)\z/i)
  puts "로컬: #{m[1]}, 도메인: #{m[2]}, TLD: #{m[3]}"
end

# 이름 있는 캡처
date = "2024-03-21"
if m = date.match(/(?<year>\d{4})-(?<month>\d{2})-(?<day>\d{2})/)
  puts "년: #{m[:year]}, 월: #{m[:month]}, 일: #{m[:day]}"
end

# scan: 모든 매칭 반환
text = "전화: 010-1234-5678, 긴급: 010-9876-5432"
phones = text.scan(/\d{3}-\d{4}-\d{4}/)
puts phones.inspect

html = "<b>굵게</b> <i>기울임</i> <b>또 굵게</b>"
tags = html.scan(/<(\w+)>(.+?)<\/\1>/)
tags.each { |tag, content| puts "태그: #{tag}, 내용: #{content}" }

# gsub with block
result = "hello world ruby".gsub(/\b\w/) { |m| m.upcase }
puts result

puts phone.gsub(/\D/, "")          # 숫자만
puts url.gsub(/https?:\/\//, "")   # 프로토콜 제거

# ===== 문자열 포맷팅 =====
name  = "철수"
score = 95.567

printf("%-10s %6.2f\n", name, score)
puts format("이름: %s, 점수: %.1f", name, score)
puts "점수: %05.1f" % score
puts "%b" % 42   # 2진수
puts "%o" % 42   # 8진수
puts "%x" % 255  # 16진수

# ===== 문자열 처리 =====
# 템플릿 패턴
def render_template(template, vars)
  template.gsub(/\{\{(\w+)\}\}/) { vars[$1.to_sym] || "{{#{$1}}}" }
end

tmpl = "안녕하세요, {{name}}님! 당신의 점수는 {{score}}입니다."
puts render_template(tmpl, name: "영희", score: 92)

# 파싱
csv_line = '"철수","25","서울","developer"'
fields = csv_line.scan(/"([^"]*)"/).flatten
puts fields.inspect

# 문자열 암호화 (간단한 시저 암호)
def caesar_cipher(text, shift)
  text.chars.map do |c|
    if c =~ /[a-z]/
      ((c.ord - "a".ord + shift) % 26 + "a".ord).chr
    elsif c =~ /[A-Z]/
      ((c.ord - "A".ord + shift) % 26 + "A".ord).chr
    else
      c
    end
  end.join
end

original  = "Hello, Ruby!"
encrypted = caesar_cipher(original, 13)
decrypted = caesar_cipher(encrypted, 13)
puts "원문: #{original}"
puts "암호: #{encrypted}"
puts "복호: #{decrypted}"
