# typed: true

require_relative "../problem"
require "sorbet-runtime"

class Solution9 < Solutionable
  extend T::Sig

  sig { override.returns(Integer) }
  def problem = 9

  class Dir < T::Enum
    enums do
      R = new
      D = new
      L = new
      U = new
    end
  end

  class Vec2 < T::Struct
    extend T::Sig

    const :x, Integer
    const :y, Integer

    sig { returns(String) }
    def to_s = "V(#{x},#{y})"

    sig { returns(String) }
    def inspect = to_s
  end

  class Node < T::Struct
    extend T::Sig

    const :pos, Vec2
    prop :prev, T.nilable(Node), default: nil
    prop :next, T.nilable(Node), default: nil

    sig { returns(Integer) }
    def x = pos.x

    sig { returns(Integer) }
    def y = pos.y

    sig { params(node: Node).void }
    def add_next(node)
      self.next = node
      node.prev = self
    end
  end

  sig { override.params(input: String).returns(String) }
  def run_1(input)
    red_tiles = T.let([], T::Array[Vec2])
    input.each_line do |line|
      x_s, y_s = line.strip.split(",")
      red_tiles.push(Vec2.new(x: x_s.to_i, y: y_s.to_i))
    end

    largest_area = 0
    red_tiles.each_with_index do |tile_a, i|
      red_tiles[(i + 1)..]&.each do |tile_b|
        area = ((tile_a.x - tile_b.x).abs + 1) * ((tile_a.y - tile_b.y).abs + 1)
        largest_area = area if area > largest_area
      end
    end

    largest_area.to_s
  end

  sig { override.params(input: String).returns(String) }
  def run_2(input)
    red_tiles = T.let([], T::Array[Node])
    input.each_line do |line|
      x_s, y_s = line.strip.split(",")
      red_tiles.push(Node.new(pos: Vec2.new(x: x_s.to_i, y: y_s.to_i)))
    end

    root = T.must(red_tiles.first)
    last_dir = T.let(nil, T.nilable(Dir))
    red_tiles.each do |tile|
      found_next, last_dir = find_next(red_tiles, tile, last_dir)
      # puts "attaching #{tile.pos}->#{found_next.pos}"

      tile.add_next(T.must(found_next))
    end

    root = T.must(red_tiles.first)
    curr = T.must(root.next)
    puts root.pos
    while curr != root
      puts "->#{curr.pos}"
      curr = T.must(curr.next)
    end

    largest_area = 0
    red_tiles.each_with_index do |a, i|
      red_tiles[(i + 1)..]&.each do |b|
        next if a.x == b.x || a.y == b.y

        area = ((a.x - b.x).abs + 1) * ((a.y - b.y).abs + 1)
        largest_area = area if area > largest_area
      end
    end

    largest_area.to_s
  end

  sig { params(tiles: T::Array[Node], tile: Node, skip_dir: T.nilable(Dir)).returns([Node, Dir]) }
  def find_next(tiles, tile, skip_dir = nil)
    found = if skip_dir != Dir::L
      tiles.find do |other|
        tile.y == other.y && tile.x < other.x
      end
    end
    if found
      return [found, Dir::R]
    end

    found = if skip_dir != Dir::U
      tiles.find do |other|
        tile.x == other.x && tile.y < other.y
      end
    end
    if found
      return [found, Dir::D]
    end

    found = if skip_dir != Dir::R
      tiles.find do |other|
        tile.y == other.y && tile.x > other.x
      end
    end
    if found
      return [found, Dir::L]
    end

    found = if skip_dir != Dir::D
      tiles.find do |other|
        tile.x == other.x && tile.y > other.y
      end
    end

    [T.must(found), Dir::U]
  end

  sig { params(shape: T::Array[Node], a: Vec2, b: Vec2).returns(T::Boolean) }
  def intersect(shape, a, b)
    #  a  ab    ou
    #  ba  b
    ab = Vec2.new(x: b.x, y: a.y)
    ba = Vec2.new(x: a.x, y: b.y)

    shape.each do |c|
      d = T.must(c.next)
      is_horizontal = c.y == d.y
    end
    # if x == other.x || y == other.y
    #   return true
    # end

    false
  end
end
