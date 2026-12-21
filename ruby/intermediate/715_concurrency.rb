# [715] 동시성 - Concurrency
# 레벨: 2 | Thread, Mutex, Fiber로 동시성 프로그래밍을 배웁니다

require "thread"

# ===== Thread 기본 =====
puts "=== Thread ==="
threads = []

5.times do |i|
  threads << Thread.new(i) do |id|
    sleep(rand * 0.1)
    puts "Thread #{id} 완료"
  end
end

threads.each(&:join)
puts "모든 스레드 완료"

# ===== Mutex: 경쟁 조건 방지 =====
puts "\n=== Mutex ==="
counter = 0
mutex   = Mutex.new

threads = 10.times.map do
  Thread.new do
    100.times do
      mutex.synchronize { counter += 1 }
    end
  end
end
threads.each(&:join)
puts "최종 카운터: #{counter}"  # 반드시 1000

# ===== Queue: 스레드 안전 큐 =====
puts "\n=== Queue ==="
queue    = Queue.new
results  = []
result_mutex = Mutex.new

# 프로듀서
producer = Thread.new do
  5.times do |i|
    queue << i
    puts "생산: #{i}"
    sleep 0.05
  end
  queue << :done
end

# 컨슈머
consumer = Thread.new do
  loop do
    item = queue.pop
    break if item == :done
    result_mutex.synchronize { results << item * item }
    puts "소비: #{item}"
  end
end

producer.join
consumer.join
puts "결과: #{results.sort.inspect}"

# ===== Fiber: 협력적 동시성 =====
puts "\n=== Fiber ==="

fibonacci = Fiber.new do
  a, b = 0, 1
  loop do
    Fiber.yield a
    a, b = b, a + b
  end
end

10.times { print "#{fibonacci.resume} " }
puts

# Enumerator as Fiber
counter_enum = Enumerator.new do |yielder|
  n = 0
  loop do
    yielder << n
    n += 1
  end
end

puts counter_enum.take(5).inspect
puts counter_enum.lazy.select(&:odd?).first(5).inspect

# ===== Thread 풀 패턴 =====
puts "\n=== 워커 풀 ==="
work_queue  = Queue.new
output_mutex = Mutex.new

workers = 3.times.map do |id|
  Thread.new do
    until (job = work_queue.pop) == :stop
      sleep 0.05
      output_mutex.synchronize { puts "Worker#{id}: #{job} 처리됨" }
    end
  end
end

10.times { |i| work_queue << "작업#{i}" }
3.times  { work_queue << :stop }
workers.each(&:join)
