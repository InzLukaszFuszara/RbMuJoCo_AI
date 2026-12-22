# frozen_string_literal: true

# Steps of a user who carries out a tutorial.

When('przepisuję pliki krok po kroku do pustego katalogu') { write_files(files_from_steps) }

When('uruchamiam program poleceniem z tutorialu') { @output = run_command(block('run')) }

# The renderer also prints information about the graphics card, before or after the output of the program.
Then('widzę wynik z tutorialu') do
  expected = block('output')
  rendered = page.has_css?('[data-result="scene.png"]', wait: 0)

  rendered ? assert_includes(@output, expected) : assert_equal(expected, @output)
end

When('wprowadzam zmianę z rozwiązania ćwiczenia') do
  show_solution
  change = blocks('from').first
  path = File.join(workshop, change['file'])
  content = File.read(path)

  assert_equal 1, content.scan(change['text']).size, "#{change['text']} has to appear once"
  File.write(path, content.sub(change['text']) { block('to') })
end

Then('widzę wynik z rozwiązania ćwiczenia') do
  assert_includes @output, block('exercise-output')
end

Then('powstaje obraz pokazany w tutorialu') do
  shown = find('[data-result] img')
  created = File.join(workshop, find('[data-result]')['data-result'])
  expected = local_path(shown['src'])

  if created.end_with?('.svg')
    assert_equal(*[expected, created].map { |path| File.read(path, universal_newline: true) })
  else
    assert_operator picture_difference(expected, created), :<, 0.02
  end
end

When('wykonuję polecenia instalacji w pustym katalogu domowym') do
  install(blocks('shell').map { |part| part['text'] }.join)
end
