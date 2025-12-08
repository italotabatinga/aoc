# typed: true

require_relative "../problem"
require "sorbet-runtime"

class Solution8 < Solutionable
  extend T::Sig

  sig { override.returns(Integer) }
  def problem = 8

  class Vec3 < T::Struct
    extend T::Sig

    const :x, Integer
    const :y, Integer
    const :z, Integer

    sig { params(other: Vec3).returns(Integer) }
    def dist2(other)
      (x - other.x) * (x - other.x) + (y - other.y) * (y - other.y) + (z - other.z) * (z - other.z)
    end

    sig { params(other: T.untyped).returns(T::Boolean) }
    def ==(other)
      self.class == other.class &&
        @x == other.x &&
        @y == other.y &&
        @z == other.z
    end

    def eql?(other) = self == other

    sig { returns(String) }
    def to_s = "V(#{x},#{y},#{z})"

    sig { returns(String) }
    def inspect = to_s

    sig { returns(Integer) }
    def hash = to_s.hash
  end

  sig { override.params(input: String).returns(String) }
  def run_1(input)
    boxes = parse_input(input)
    distances = calc_distances(boxes)
    circuits = T.let([], T::Array[T::Set[Vec3]])
    shortest_distances_connected = 0
    distances.sort_by { |k, _| Math.sqrt(k) }.each do |dist, (box_a, box_b)|
      circuit_a = circuits.find { |c| c.include?(box_a) }
      circuit_b = circuits.find { |c| c.include?(box_b) }
      if circuit_a.nil? && circuit_b.nil?
        circuits.push(Set[box_a, box_b])
      elsif circuit_a.nil?
        T.must(circuit_b).add(box_a)
      elsif circuit_b.nil?
        T.must(circuit_a).add(box_b)
      elsif circuit_a != circuit_b
        circuit_a.merge(circuit_b)
        circuits.delete(circuit_b)
      end

      shortest_distances_connected += 1
      break if shortest_distances_connected == 1000
    end

    circuits.sort_by { |c| -c.size }.first(3).reduce(1) { |acc, curr| acc * curr.size }.to_s
  end

  sig { override.params(input: String).returns(String) }
  def run_2(input)
    boxes = parse_input(input)
    distances = calc_distances(boxes)
    circuits = T.let([], T::Array[T::Set[Vec3]])

    x_multiplied = 0
    distances.sort_by { |k, _| Math.sqrt(k) }.each do |dist, (box_a, box_b)|
      circuit_a = circuits.find { |c| c.include?(box_a) }
      circuit_b = circuits.find { |c| c.include?(box_b) }
      if circuit_a.nil? && circuit_b.nil?
        circuits.push(Set[box_a, box_b])
      elsif circuit_a.nil?
        T.must(circuit_b).add(box_a)
      elsif circuit_b.nil?
        T.must(circuit_a).add(box_b)
      elsif circuit_a != circuit_b
        circuit_a.merge(circuit_b)
        circuits.delete(circuit_b)
      end

      if boxes.size == T.must(circuits.first).size
        x_multiplied = box_a.x * box_b.x
        break
      end
    end

    x_multiplied.to_s
  end

  sig { params(input: String).returns(T::Array[Vec3]) }
  def parse_input(input)
    boxes = T.let([], T::Array[Vec3])
    input.each_line do |line|
      x_s, y_s, z_s = line.strip.split(",")
      boxes.push(Vec3.new(x: x_s.to_i, y: y_s.to_i, z: z_s.to_i))
    end
    boxes
  end

  sig { params(boxes: T::Array[Vec3]).returns(T::Hash[Integer, [Vec3, Vec3]]) }
  def calc_distances(boxes)
    distances = T.let({}, T::Hash[Integer, [Vec3, Vec3]])
    boxes.each_with_index do |box_a, i|
      T.must(boxes[(i + 1)..]).each do |box_b|
        dist = box_a.dist2(box_b)
        distances[dist] = [box_a, box_b]
      end
    end
    distances
  end
end
