# frozen_string_literal: true

require_relative 'naming'

# Writes the tables of functions in ROADMAP.md, everything below MARKER.
class Roadmap
  MARKER = '<!-- Tabele poniżej zapisuje `rake roadmap`. -->'
  VERSIONS = {
    '0.1.0' => ['Virtual file system', 'Asset cache', 'Parse and compile', 'Main simulation', 'Initialization',
                'Error and memory'],
    '0.2.0' => ['Standard math', 'Vector math', 'Sparse math', 'Quaternions', 'Poses', 'Decompositions / Solvers',
                'Miscellaneous'],
    '0.3.0' => ['Components', 'Sub components', 'Support', 'Ray casting', 'Derivatives', 'Printing',
                'Signed Distance Functions'],
    '0.4.0' => ['Attachment', 'Tree elements', 'Non-tree elements', 'Set actuator parameters', 'Assets',
                'Find and get utilities', 'Attribute setters', 'Attribute getters', 'Spec utilities',
                'Element initialization', 'Element casting'],
    '0.5.0' => ['Plugins', 'Resources', 'Threads', 'Batched simulation'],
    '0.6.0' => %w[Interaction Visualization],
    '0.7.0' => ['OpenGL rendering', 'UI framework'],
    '0.8.0' => ['Filament rendering']
  }.freeze

  def initialize(headers)
    @sections = headers.functions.group_by(&:section).transform_values { |list| list.map(&:name) }
    @sections['Standard math'] = headers.macros.keys
    @globals = headers.globals.map(&:name)
    unplanned = @sections.keys - VERSIONS.values.flatten
    raise "sections without a version: #{unplanned.join(', ')}" unless unplanned.empty?
  end

  def write_to(path)
    introduction = File.read(path).split(MARKER).first
    File.write(path, "#{introduction}#{MARKER}\n\n#{summary}\n#{tables.join("\n")}")
  end

  private

  def total = @sections.values.sum(&:size)

  def summary
    done = 0
    rows = VERSIONS.map do |version, sections|
      count = sections.sum { |section| @sections.fetch(section).size }
      done += count
      "| #{version} | #{sections.join(', ')} | #{count} | #{done} | #{(100.0 * done / total).round(1)}% |"
    end
    "## Funkcje w wersjach\n\n| Wersja | Grupy funkcji | Funkcje | Razem | Pokrycie API |\n|---|---|---:|---:|---:|\n" \
      "#{rows.join("\n")}\n"
  end

  def tables
    functions = VERSIONS.flat_map do |version, sections|
      ["## Wersja #{version}\n", *sections.map { |section| table(section, @sections.fetch(section)) }]
    end
    functions << "## Wersja 0.9.0\n" << table('Zmienne globalne (nie są funkcjami)', @globals, prefix: 'Zmienna')
  end

  def table(title, names, prefix: 'Funkcja')
    rows = names.map { |name| "| `#{name}` | `MuJoCo.#{ruby_name(name, prefix)}` |" }
    "### #{title}\n\n| #{prefix} MuJoCo C API | Metoda w gemie Ruby |\n|---|---|\n#{rows.join("\n")}\n"
  end

  def ruby_name(name, prefix) = prefix == 'Funkcja' ? Naming.method_name(name) : name.downcase
end
