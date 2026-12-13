class Statistics
  def initialize(values)
    @values = values.compact.map(&:to_f)
  end

  def to_h
    return { count: 0, min: nil, max: nil, mean: nil, std_dev: nil } if @values.empty?
    mean = @values.sum / @values.size
    variance = @values.sum { |v| (v - mean)**2 } / @values.size
    {
      count: @values.size,
      min: @values.min.round(2),
      max: @values.max.round(2),
      mean: mean.round(2),
      std_dev: Math.sqrt(variance).round(2)
    }
  end
end
