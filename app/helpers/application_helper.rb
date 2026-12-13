module ApplicationHelper
  def grade_badge(value)
    return "-" if value.nil?
    number_with_precision(value, precision: 2, strip_insignificant_zeros: true)
  end

  def overall_grade_badge(overall, graded_weight)
    return grade_badge(nil) if overall.nil?
    return grade_badge(overall) if graded_weight.to_d >= 1
    safe_join([ grade_badge(overall), " ", content_tag(:span, "(so far, #{weight_percent(graded_weight)} graded)", class: "muted small") ])
  end

  def weight_percent(weight)
    "#{number_with_precision(weight.to_d * 100, precision: 2, strip_insignificant_zeros: true)}%"
  end

  def delete_button(label, path, confirm:, size: nil)
    button_to label, path, method: :delete, form: { class: "inline", onsubmit: "return confirm(#{confirm.to_json})" }
  end
end
