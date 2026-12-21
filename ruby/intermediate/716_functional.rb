# [716] 함수형 프로그래밍 - Functional Programming
# 레벨: 2 | 함수 합성, 커링, 불변성으로 함수형 스타일로 코딩합니다

# ===== 함수 합성 =====
double  = ->(x) { x * 2 }
add_one = ->(x) { x + 1 }
square  = ->(x) { x * x }

# 수동 합성
double_then_add = ->(x) { add_one.(double.(x)) }
puts double_then_add.(5)  # 11

# compose 유틸
def compose(*fns)
  ->(x) { fns.reverse.reduce(x) { |v, f| f.(v) } }
end

pipeline = compose(square, add_one, double)
puts pipeline.(3)   # (3*2+1)^2 = 49

# ===== 커링 =====
multiply = ->(a, b) { a * b }
curried  = multiply.curry

triple    = curried.(3)
puts triple.(5)    # 15
puts triple.(10)   # 30

puts [1, 2, 3, 4, 5].map(&triple).inspect

# 키워드 커링
def power(base, exp)
  base ** exp
end

square_fn = method(:power).curry.(2)  # base=2 고정
puts [1, 2, 3, 4, 5].map { |n| square_fn.(n) }.inspect

# ===== 불변 데이터 처리 =====
original = [3, 1, 4, 1, 5, 9, 2, 6, 5, 3]

# 원본 변경 없이 변환
evens   = original.select(&:even?)
doubled = original.map { |n| n * 2 }
sorted  = original.sort
unique  = original.uniq

puts "원본: #{original.inspect}"
puts "짝수: #{evens.inspect}"
puts "2배: #{doubled.inspect}"
puts "정렬: #{sorted.inspect}"
puts "중복제거: #{unique.inspect}"

# ===== 데이터 파이프라인 =====
students = [
  { name: "철수", grade: 3, score: 88 },
  { name: "영희", grade: 2, score: 95 },
  { name: "민수", grade: 3, score: 72 },
  { name: "지영", grade: 1, score: 90 },
  { name: "현우", grade: 2, score: 65 },
]

top = students
  .select  { |s| s[:score] >= 80 }
  .sort_by { |s| -s[:score] }
  .each_with_index
  .map     { |s, i| "#{i+1}위: #{s[:name]}(#{s[:score]})" }

puts "\n=== 상위 학생 ==="
puts top

# ===== 메모이제이션 =====
def memoize(&block)
  cache = {}
  ->(n) { cache[n] ||= block.(n) }
end

fib = memoize { |n| n <= 1 ? n : fib.(n-1) + fib.(n-2) }
puts "\n피보나치:"
puts (0..10).map { |n| fib.(n) }.inspect

# tally: 빈도 집계
words = "the quick brown fox jumps over the lazy dog the".split
puts "\n단어 빈도: #{words.tally.sort_by { |_, v| -v }.inspect}"
