# typed: true

require_relative "../problem"
require "sorbet-runtime"

class Solution10 < Solutionable
  extend T::Sig

  sig { override.returns(Integer) }
  def problem = 10

  State = T.type_alias { T::Array[Integer] }

  class Machine < T::Struct
    extend T::Sig

    MAX = 999_999_999

    const :lights, State
    const :lights_goal, State
    const :buttons, T::Array[State]
    const :joltages, State

    prop :graph, T::Hash[State, T::Array[State]], default: {}

    sig { void }
    def build_map
      unexplored_states = T.let([lights], T::Array[State])
      while (state = unexplored_states.pop)
        graph[state] = []
        buttons.each do |button|
          new_state = state.clone
          button.each { |b| new_state[b] = (T.must(new_state[b]) + 1) % 2 }

          T.must(graph[state]).push(new_state)

          unless graph.has_key?(new_state)
            unexplored_states.push(new_state)
          end
        end
      end
    end

    sig { returns(Integer) }
    def find_goal
      unexplored_states = T.let([lights_goal], T::Array[State])
      min_path_map = T.let({}, T::Hash[State, Integer])
      min_path_map[lights_goal] = 0

      while (state = unexplored_states.shift)
        min_path = T.must(min_path_map[state])
        next_states = T.must(graph[state])

        next_states.each do |next_state|
          min_next_state = min_path_map[next_state]
          if min_next_state.nil? || min_next_state > min_path + 1
            min_path_map[next_state] = min_path + 1
            unexplored_states.push(next_state)
          end
        end
      end

      T.must(min_path_map[lights])
    end

    sig { returns(Integer) }
    def find_joltage
      # c = [3, 4]

      #     # Bounds: x in [0,4], y in [0,10]
      #     bounds = [
      #         (0, 4),   # x
      #         (0, 10),  # y
      #     ]

      #     # Constraints: 2x + y >= 7
      #     constraints = [
      #         ([2, 1], ">=", 7),
      #     ]
      min_target = [1] * buttons.size
      upper_bounds = [MAX] * buttons.size # lower bound is always 0

      constraints = T.let(joltages.map.with_index do |joltage, i|
        vars = buttons.map.with_index do |b, j|
          if b.include?(i)
            upper_bounds[j] = joltage if joltage < T.must(upper_bounds[j])
            j
          end
        end.compact
        [vars, joltage]
      end.to_h, T::Hash[State, Integer])

      # puts "old constraints #{constraints}"
      constraints_improved = T.let(true, T::Boolean)
      while constraints_improved
        constraints_improved = false

        delete_elements = []
        new_constraints = T.let({}, T::Hash[State, Integer])
        constraints.each_with_index do |(var_a, t_a), i|
          constraints.each_with_index do |(var_b, t_b), j|
            next if var_a == var_b

            if (var_a - var_b).empty?
              var_diff = var_b - var_a
              t_diff = t_b - t_a
              new_constraints[var_diff] = t_diff
              # new_constraints.push([var_diff, t_diff])
              delete_elements.push(var_b)
            end
          end

          # puts "\t#{var_a}: constraints #{constraints}"
          # sleep(1)
        end

        delete_elements.uniq!
        if delete_elements.size > 0
          constraints_improved = true
          delete_elements.each { |el| constraints[el] = nil }
        end
        constraints = constraints.compact.merge(new_constraints)
      end
      # puts "new constraints #{constraints}"

      is_feasible = lambda do |multipliers, next_index|
        constraints.all? do |vars, target|
          sum_assigned = 0
          rest_sum = 0
          vars.each do |i|
            if i < next_index
              sum_assigned += multipliers[i]
            else
              rest_sum += T.must(upper_bounds[i])
            end
          end

          # puts "\t#{multipliers}, #{next_index}"
          # puts "\t#{vars}, #{target}"
          # puts "\tassigned #{sum_assigned}, rest #{rest_sum}"

          target.between?(sum_assigned, sum_assigned + rest_sum)
        end
      end

      calc_target = lambda do |input|
        input.zip(min_target).sum { |i, m| i * m }
      end

      lower_bound_partial = lambda do |multipliers, index|
        multipliers.zip(min_target[..index]).sum { |m, c| m * c }
      end

      puts "joltages #{joltages}"
      puts "mini #{min_target}"
      puts "bounds #{upper_bounds}"
      puts "constraints #{constraints}"

      n = buttons.size
      best_target = T.let(MAX, Integer)
      best_sol = T.let(nil, T.nilable(State))

      dfs = lambda do |index, partial_x|
        # puts "\tsearching #{index}: #{partial_x}"
        if index == n
          if is_feasible.call(partial_x, index)
            target = calc_target.call(partial_x)
            if target < best_target
              best_target = target
              best_sol = partial_x.clone
            end
          end

          next
        end

        lb_estimate = lower_bound_partial.call(partial_x, index)

        next if lb_estimate >= best_target

        ub = upper_bounds[index]
        (0..ub).each do |v|
          new_partial = [*partial_x, v]
          if is_feasible.call(new_partial, index + 1)
            # dfs(i + 1, x, current_sum + v)
            dfs.call(index + 1, new_partial)
          end
        end
      end

      dfs.call(0, [])

      puts
      puts "best target #{best_target}"
      puts "best sol #{best_sol}"
      puts

      # unexplored_states = T.let([joltages], T::Array[State])
      # min_path_map = T.let({}, T::Hash[State, Integer])
      # min_path_map[joltages] = 0

      # sorted_buttons = buttons.sort_by(&:size)
      # while (state = unexplored_states.pop)
      #   min_path = T.must(min_path_map[state])
      #   # puts "unexplored #{unexplored_states}"
      #   # puts "exploring state #{state}"
      #   # puts "min_path #{min_path}"
      #   # sleep(1)
      #   next_states = sorted_buttons.filter_map do |button|
      #     next_state = state.clone
      #     button.each do |b|
      #       next_state[b] = T.must(next_state[b]) - 1
      #     end
      #     next if next_state.any? { |x| x < 0 }

      #     next_state
      #   end

      #   next_states.each do |next_state|
      #     min_next_state = min_path_map[next_state]
      #     if min_next_state.nil? || min_next_state > min_path + 1
      #       min_path_map[next_state] = min_path + 1
      #       unexplored_states.push(next_state)
      #     end
      #   end
      # end

      best_target
    end
  end

  sig { override.params(input: String).returns(String) }
  def run_1(input)
    machines = T.let([], T::Array[Machine])
    input.each_line do |line|
      machines.push(parse_line(line))
    end
    machines.each(&:build_map)

    sum = machines.sum { |m| m.find_goal }
    sum.to_s
  end

  sig { override.params(input: String).returns(String) }
  def run_2(input)
    machines = T.let([], T::Array[Machine])
    input.each_line do |line|
      machines.push(parse_line(line))
    end
    machines.each(&:build_map)
    puts "builded map"

    sum = machines.sum { |m|
      puts x = m.find_joltage
      x
    }
    sum.to_s
  end

  sig { params(line: String).returns(Machine) }
  def parse_line(line)
    left_part, rest = line.strip.split("]")
    middle_part, right_part = T.must(rest).split("{")
    lights_goal = T.must(T.must(left_part).chars.map { |c| (c == "#") ? 1 : 0 }[1..])
    lights = [0] * lights_goal.size
    buttons = T.must(middle_part&.strip&.split(" ")&.map { |s| T.must(s[1...-1]&.split(",")&.map(&:to_i)) })
    joltages = T.must(T.must(right_part)[...-1]&.split(",")&.map(&:to_i))
    Machine.new(lights:, lights_goal:, buttons:, joltages:)
  end
end
