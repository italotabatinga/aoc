# typed: true

require_relative "../problem"
require "sorbet-runtime"

class Solution7 < Solutionable
  extend T::Sig

  sig { override.returns(Integer) }
  def problem = 7

  class Vec2 < T::Struct
    extend T::Sig

    const :x, Integer
    const :y, Integer

    def self.zero = new(x: 0, y: 0)

    sig { returns(T::Boolean) }
    def zero? = x == 0 && y == 0

    sig { params(other: T.untyped).returns(T::Boolean) }
    def ==(other)
      self.class == other.class &&
        @x == other.x &&
        @y == other.y
    end

    def eql?(other) = self == other

    sig { returns(String) }
    def to_s = "V(#{x},#{y})"

    sig { returns(String) }
    def inspect = to_s

    sig { returns(Integer) }
    def hash = to_s.hash
  end

  Beams = T.type_alias { T::Hash[Vec2, Integer] }

  class SplitterNode < T::Struct
    extend T::Sig

    const :pos, Vec2
    prop :count, Integer, default: 0
    prop :parents, T::Array[SplitterNode], default: []
    prop :children, [T.nilable(SplitterNode), T.nilable(SplitterNode)], default: [nil, nil]

    sig { params(n: Integer).void }
    def add_count(n)
      self.count += n
    end

    sig { params(node: SplitterNode).void }
    def add_left(node)
      raise "Error! #{pos} #{node}" if !children[0].nil?

      children[0] = node
      node.parents.push(self)
    end

    sig { params(node: SplitterNode).void }
    def add_right(node)
      raise "Error! #{pos} #{node}" if !children[1].nil?

      children[1] = node
      node.parents.push(self)
    end
  end

  sig { override.params(input: String).returns(String) }
  def run_1(input)
    splitter_nodes = T.let([], T::Array[SplitterNode])
    input.each_line.with_index do |line, i|
      line.strip.each_char.with_index do |char, j|
        case char
        when "S"
          # assumindo que o primeiro splitter é a raiz
        when "^"
          splitter_node = SplitterNode.new(pos: Vec2.new(x: j, y: i))
          splitter_nodes.push(splitter_node)
        end
      end
    end

    splitter_nodes.each_with_index do |node, i|
      left_node = splitter_nodes[(i + 1)..]&.find do |c_node|
        c_node.pos.y > node.pos.y && node.pos.x == c_node.pos.x - 1
      end
      right_node = splitter_nodes[(i + 1)..]&.find do |c_node|
        c_node.pos.y > node.pos.y && node.pos.x == c_node.pos.x + 1
      end
      node.add_left(left_node) if left_node
      node.add_right(right_node) if right_node
    end

    to_be_walked = [T.must(splitter_nodes.first)]
    walked = T.let(Set.new, T::Set[SplitterNode])
    count = 0
    while (node = to_be_walked.pop)
      next if walked.include?(node)

      count += 1
      walked.add(node)
      node.children.each do |c_node|
        if !c_node.nil? && !walked.include?(c_node)
          to_be_walked.push(c_node)
        end
      end
    end

    count.to_s
  end

  sig { override.params(input: String).returns(String) }
  def run_2(input)
    splitter_nodes = T.let([], T::Array[SplitterNode])
    input.each_line.with_index do |line, i|
      line.strip.each_char.with_index do |char, j|
        case char
        when "^"
          splitter_node = SplitterNode.new(pos: Vec2.new(x: j, y: i))
          splitter_nodes.push(splitter_node)
        end
      end
    end

    splitter_nodes.each_with_index do |node, i|
      left_node = splitter_nodes[(i + 1)..]&.find do |c_node|
        c_node.pos.y > node.pos.y && node.pos.x == c_node.pos.x - 1
      end
      right_node = splitter_nodes[(i + 1)..]&.find do |c_node|
        c_node.pos.y > node.pos.y && node.pos.x == c_node.pos.x + 1
      end
      node.add_left(left_node) if left_node
      node.add_right(right_node) if right_node
    end

    root = T.must(splitter_nodes.first)

    sorted_nodes = splitter_nodes.sort_by do |node|
      [-node.pos.y, node.children.compact.size]
    end
    sorted_nodes.each do |node|
      right, left = node.children
      node.add_count(1) if left.nil?
      node.add_count(1) if right.nil?
      node.parents.each { |p| p.add_count(node.count) }
    end

    root.count.to_s
  end
end
