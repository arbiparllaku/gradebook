module Semester
  SEASONS = { "win" => 0, "spr" => 1, "sum" => 2, "fal" => 3, "aut" => 3 }.freeze

  module_function

  def sort_key(label)
    season, year = label.to_s.downcase.split
    [ year.to_i, SEASONS.fetch(season.to_s[0, 3], -1) ]
  end

  def sort(labels)
    labels.uniq.sort_by { |l| sort_key(l) }
  end

  def recent(labels, count)
    sort(labels).last(count).reverse
  end

  def between?(label, from, to)
    key = sort_key(label)
    (from.blank? || (key <=> sort_key(from)) >= 0) && (to.blank? || (key <=> sort_key(to)) <= 0)
  end
end
