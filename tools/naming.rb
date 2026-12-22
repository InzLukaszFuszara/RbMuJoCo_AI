# frozen_string_literal: true

# Turns MuJoCo C names into Ruby names: the prefix stays, the rest becomes snake_case.
module Naming
  # Names whose acronyms cannot be split by rule.
  EXCEPTIONS = { 'mju_boxQPmalloc' => 'mju_box_qp_malloc' }.freeze

  module_function

  def method_name(c_name)
    EXCEPTIONS.fetch(c_name) do
      c_name.sub('HField', 'Hfield')
            .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
            .gsub(/([a-z])([A-Z])/, '\1_\2')
            .downcase
    end
  end

  def constant_name(c_name) = c_name.upcase

  # Parameters keep their C names in snake_case. A matrix such as +A+ becomes +mat_a+.
  def parameter_name(c_name)
    return "mat_#{c_name.downcase}" if c_name.match?(/\A[A-Z]\z/)

    name = c_name.gsub(/([a-z])([A-Z])/, '\1_\2').downcase
    %w[def end next self].include?(name) ? "#{name}_" : name
  end
end
