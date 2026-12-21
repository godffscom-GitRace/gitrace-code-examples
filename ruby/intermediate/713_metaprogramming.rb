# [713] 메타프로그래밍 - Metaprogramming
# 레벨: 2 | Ruby의 동적 코드 생성과 리플렉션을 배웁니다

# method_missing: 없는 메서드 처리
class DynamicFinder
  def initialize(data)
    @data = data
  end

  def method_missing(name, *args)
    key = name.to_s.sub(/^find_by_/, "").to_sym
    if name.to_s.start_with?("find_by_")
      @data.find { |item| item[key] == args[0] }
    else
      super
    end
  end

  def respond_to_missing?(name, include_private = false)
    name.to_s.start_with?("find_by_") || super
  end
end

users = [
  { name: "철수", age: 25, city: "서울" },
  { name: "영희", age: 30, city: "부산" },
  { name: "민수", age: 25, city: "서울" }
]

finder = DynamicFinder.new(users)
puts finder.find_by_name("영희").inspect
puts finder.find_by_age(25).inspect

# define_method: 동적 메서드 정의
class Temperature
  %w[celsius fahrenheit kelvin].each do |unit|
    define_method("to_#{unit}") do
      case unit
      when "celsius"    then @celsius
      when "fahrenheit" then @celsius * 9.0 / 5 + 32
      when "kelvin"     then @celsius + 273.15
      end
    end
  end

  def initialize(celsius)
    @celsius = celsius
  end
end

temp = Temperature.new(100)
puts "섭씨: #{temp.to_celsius}"
puts "화씨: #{temp.to_fahrenheit}"
puts "켈빈: #{temp.to_kelvin}"

# open class: 기존 클래스 재열기
class Integer
  def factorial
    return 1 if self <= 1
    self * (self - 1).factorial
  end

  def times_do
    i = 0
    while i < self
      yield i
      i += 1
    end
  end
end

puts 5.factorial
3.times_do { |i| print "#{i} " }
puts

# instance_variable_get/set
class Config
  DEFAULTS = { timeout: 30, retries: 3, debug: false }

  DEFAULTS.each_key do |key|
    define_method(key) { instance_variable_get("@#{key}") }
    define_method("#{key}=") { |v| instance_variable_set("@#{key}", v) }
  end

  def initialize(opts = {})
    DEFAULTS.merge(opts).each { |k, v| send("#{k}=", v) }
  end
end

config = Config.new(timeout: 60, debug: true)
puts "timeout: #{config.timeout}"
puts "debug: #{config.debug}"

# send: 동적 메서드 호출
puts "hello".send(:upcase)
puts [1, 2, 3].send(:map) { |n| n * 2 }.inspect
