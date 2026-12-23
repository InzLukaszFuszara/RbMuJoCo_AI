# frozen_string_literal: true

Given('otwieram w Rails model {string}') { |name| open_viewer(name) }
Given('otwieram w Rails zatrzymany model {string}') { |name| open_viewer(name, autoplay: false) }
Given('otwieram w Rails model z tekstu z {int} kulkami') { |balls| open_viewer('xml', balls:) }

When('strona usuwa widok i dodaje go ponownie') do
  page.execute_script(<<~JS)
    const viewer = #{RailsPage::VIEWER};
    const place = viewer.parentElement;
    viewer.remove();
    place.append(viewer);
  JS
  wait_for_viewer
end

When('przeciągam scenę lewym przyciskiem') { drag(:left) }
When('przeciągam scenę prawym przyciskiem') { drag(:right) }

When(/^kręcę kółkiem nad sceną w (górę|dół)$/) do |direction|
  x, y = center
  mouse.move(x:, y:)
  page.driver.browser.page.command('Input.dispatchMouseEvent', type: 'mouseWheel', x:, y:, deltaX: 0,
                                                               deltaY: direction == 'dół' ? 400 : -400)
end

When('klikam w widoku {string}') { |text| click_in_viewer(text) }

When('naciskam w widoku klawisz {string}') do |key|
  page.execute_script("#{RailsPage::VIEWER}.focus()")
  page.driver.browser.keyboard.type(key.length > 1 ? key.to_sym : key)
end

Then('przeglądarka używa wersji MuJoCo z pliku Rakefile') do
  version = File.read(File.join(TutorialPage::ROOT, 'Rakefile'))[/^MUJOCO_VERSION = '(.+)'/, 1]

  assert_equal version, viewer('viewer.mujoco.mj_versionString()')
end

Then('czas symulacji płynie') { wait_until { simulated_time > 0.2 } }

Then('kulka wahadła opada') { assert_operator viewer('viewer.data.qpos[0]'), :>, 0.01 }

Then('po {int} krokach stan jest taki sam jak w Ruby') do |steps|
  viewer("{ for (let step = 0; step < #{steps}; step += 1) viewer.step(); }")
  FileUtils.cp_r("#{RailsPage::EXAMPLE}/public/models/.", workshop)
  write_files('state.rb' => <<~RUBY)
    require 'rb_mujoco'
    model = MuJoCo.mj_load_xml('#{viewer('viewer.getAttribute("model")').split('/').last}', nil, nil, 0)
    data = MuJoCo.mj_make_data(model)
    #{steps}.times { MuJoCo.mj_step(model, data) }
    puts data.qpos.to_a.inspect
  RUBY
  output = run_command('ruby state.rb')

  JSON.parse(output).zip(viewer('[...viewer.data.qpos]')) { |ruby, browser| assert_in_delta ruby, browser, 1e-6 }
end

Then('model ma {int} ruchomych ciał') { |count| assert_equal count, viewer('viewer.model.nv') / 6 }

Then('zamiast sceny widzę komunikat {string}') do |text|
  assert_equal 'error', viewer('viewer.getAttribute("state")')
  assert_includes viewer('viewer.shadowRoot.querySelector(".message").textContent'), text
  refute viewer('Boolean(viewer.shadowRoot.querySelector("canvas"))')
end
