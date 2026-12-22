# frozen_string_literal: true

# Steps of a user who moves around the page.

Given('otwieram stronę w języku {string}') do |language|
  open_page
  click_link(language, exact: true)
end

When('zmieniam język na {string}') { |language| click_link(language, exact: true) }
When('otwieram stronę ponownie') { open_page }
When('otwieram adres {string}') { |hash| open_page(hash) }
When('zaznaczam pole {string}') { |label| check(label) }
When('klikam przycisk {string}') { |name| click_button(name) }

When('przewijam kółkiem myszki w dół') do
  page.driver.browser.page.command('Input.dispatchMouseEvent', type: 'mouseWheel', x: 640, y: 450,
                                                               deltaX: 0, deltaY: 600)
end

Given('ekran ma szerokość {int} punktów') { |width| page.current_window.resize_to(width, 844) }

When('wybieram tutorial {string}') do |title|
  find('.entry strong', text: title, exact_text: true).click

  assert_selector('h1', text: title, exact_text: true)
end

When('wybieram z menu {string}') { |title| within('#tutorial-list') { click_link(title) } }

When('klikam przycisk {string} przy pliku {string}') do |name, file|
  within(first("[data-file='#{file}']")) { click_button(name) }
end

When('klikam odnośnik {string}') { |name| within('.pager') { click_link(name) } }

When('naciskam klawisze {string}') do |keys|
  keys.split(', ').each { |key| page.driver.browser.keyboard.type(key.size > 1 ? key.to_sym : key) }
end

Then('widzę tutorial {string}') { |title| assert_selector('h1', text: title, exact_text: true) }
Then('widzę tekst {string}') { |text| assert_text(text) }
Then('strona jest w języku {string}') { |language| assert_selector("html[lang='#{language}']") }

Then('na liście jest {int} tutoriali podstawowych, {int} średnio zaawansowanych i {int} eksperckich') do |*counts|
  assert_equal(counts, %w[basic intermediate expert].map { |level| all("[data-level='#{level}'] .entry").size })
end

Then('każdy tutorial na stronie zgadza się z plikiem źródłowym w obu językach') do
  sources.to_a.product(%w[pl en]).each do |(id, source), language|
    open_page("#/#{language}/#{id}")

    assert_selector('h1', text: source['title'][language], exact_text: true)
    show_solution

    assert_equal source['steps'].filter_map { |step| step['code'] }, blocks('file').map { |part| part['text'] }, id
    assert_equal source['output'], block('output'), id
    assert_equal source['exercise']['output'], block('exercise-output'), id
    assert_equal source['steps'].size + 1, step_texts.size, id
    assert(step_texts.none?(&:empty?), id)
  end
end

Then('schowek zawiera kod z pliku {string}') do |file|
  assert_selector(:button, 'Skopiowano')

  assert_equal files_from_steps[file], paste
end

Then('pliki do pobrania są takie same jak przepisane krok po kroku') do
  downloads = all('a[download]').to_h do |link|
    [link['download'], URI::RFC2396_Parser.new.unescape(link['href'].split(',', 2).last).force_encoding('UTF-8')]
  end

  assert_equal files_from_steps, downloads
end

Then('przycisk {string} prowadzi kolejno przez {int} tutoriali') do |name, count|
  titles = [find('h1').text]
  while page.has_css?('.pager a', text: name, wait: 0)
    within('.pager') { click_link(name) }
    assert_no_selector('h1', text: titles.last, exact_text: true)
    titles << find('h1').text
  end

  assert_equal count, titles.uniq.size
end

Then('strona nie wystaje poza ekran') do
  assert_equal(*page.evaluate_script('[document.documentElement.scrollWidth, window.innerWidth]'))
end
